# frozen_string_literal: true

module Community
  module AssistantUiDiffViewer
    # The diff the viewer renders, worked out on the server: a unified patch
    # read the way parse-diff reads it (one file per diff/---/+++ header, one
    # hunk per @@ line), or two texts compared line by line the way jsdiff's
    # diffLines compares them (a line LCS; removed lines before added ones in
    # each changed run). Also the split-view pairing and the unified text the
    # copy button writes. Adapted from assistant-ui's diff-viewer (MIT,
    # Copyright (c) 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    module Diff
      # type is :add, :del, :normal or :marker ("\ No newline at end of file").
      Line = Struct.new(:type, :content, :old_number, :new_number)
      Hunk = Struct.new(:header, :lines)
      FileDiff = Struct.new(:old_name, :new_name, :hunks) do
        def lines = hunks.flat_map(&:lines)
        def additions = lines.count { _1.type == :add }
        def deletions = lines.count { _1.type == :del }
      end

      HUNK = /\A@@\s+-(\d+)(?:,(\d+))?\s+\+(\d+)(?:,(\d+))?\s@@/
      GIT = %r{\Adiff --git (?:"?a/)?(\S+?)"? (?:"?b/)?(\S+?)"?\z}
      # Above this many cells the LCS table is skipped: every old line is
      # removed and every new one added.
      MAX_CELLS = 4_000_000

      module_function

      def parse(patch)
        files = []
        file = hunk = nil
        old_no = new_no = old_left = new_left = 0
        start = lambda do
          files << (file = FileDiff.new(nil, nil, []))
          hunk = nil
        end
        patch.to_s.split(/\r?\n/).each do |line|
          if hunk && line.start_with?("\\")
            hunk.lines << Line.new(:marker, line)
          elsif hunk && line.match?(/\A[ +-]|\A\z/) &&
                (old_left.positive? || new_left.positive? || !line.match?(/\A(?:--- |\+\+\+ )|\A\z/))
            case line[0]
            when "+"
              hunk.lines << Line.new(:add, line[1..], nil, new_no)
              new_no += 1
              new_left -= 1
            when "-"
              hunk.lines << Line.new(:del, line[1..], old_no, nil)
              old_no += 1
              old_left -= 1
            else
              hunk.lines << Line.new(:normal, line[1..].to_s, old_no, new_no)
              old_no += 1
              new_no += 1
              old_left -= 1
              new_left -= 1
            end
          elsif line.start_with?("diff ")
            start.call
            if (git = GIT.match(line))
              file.old_name = git[1]
              file.new_name = git[2]
            end
          elsif line.start_with?("--- ")
            start.call if file.nil? || file.hunks.any?
            file.old_name = file_name(line[4..])
          elsif line.start_with?("+++ ")
            start.call if file.nil?
            file.new_name = file_name(line[4..])
          elsif (match = HUNK.match(line))
            start.call if file.nil?
            file.hunks << (hunk = Hunk.new(line, []))
            old_no = match[1].to_i
            new_no = match[3].to_i
            old_left = match[2] ? match[2].to_i : 1
            new_left = match[4] ? match[4].to_i : 1
          end
        end
        files
      end

      def compare(old_text, new_text)
        lines = []
        old_no = new_no = 1
        changes(tokens(old_text), tokens(new_text)).each do |type, value|
          parts = value.sub(/\n\z/, "").split("\n", -1)
          parts = [ "" ] if parts.empty?
          parts.each do |content|
            case type
            when :add
              lines << Line.new(:add, content, nil, new_no)
              new_no += 1
            when :del
              lines << Line.new(:del, content, old_no, nil)
              old_no += 1
            else
              lines << Line.new(:normal, content, old_no, new_no)
              old_no += 1
              new_no += 1
            end
          end
        end
        old_count = lines.count { _1.type != :add }
        new_count = lines.count { _1.type != :del }
        header = "@@ -#{old_count.zero? ? 0 : 1},#{old_count} +#{new_count.zero? ? 0 : 1},#{new_count} @@"
        Hunk.new(header, lines)
      end

      # Left is the old side, right the new: a run of removed lines pairs
      # with the added run after it, row by row.
      def split_pairs(lines)
        pairs = []
        i = 0
        while i < lines.length
          line = lines[i]
          if line.type == :normal
            pairs << [ line, line ]
            i += 1
          elsif line.type == :del
            dels = []
            dels << lines[(i += 1) - 1] while i < lines.length && lines[i].type == :del
            adds = []
            adds << lines[(i += 1) - 1] while i < lines.length && lines[i].type == :add
            [ dels.length, adds.length ].max.times { pairs << [ dels[_1], adds[_1] ] }
          else
            pairs << [ nil, line ]
            i += 1
          end
        end
        pairs
      end

      def unified_text(file)
        name = ->(value, prefix) { value == "/dev/null" ? value : "#{prefix}/#{value || "file"}" }
        rows = [ "--- #{name.(file.old_name, "a")}", "+++ #{name.(file.new_name, "b")}" ]
        file.hunks.each do |hunk|
          rows << hunk.header
          hunk.lines.each do |line|
            rows << (line.type == :marker ? line.content : "#{{ add: "+", del: "-" }.fetch(line.type, " ")}#{line.content}")
          end
        end
        rows.join("\n")
      end

      def file_name(value)
        value = value.to_s.split("\t").first.to_s.strip.delete_prefix('"').delete_suffix('"')
        value.sub(%r{\A[ab]/}, "")
      end

      # jsdiff's line tokens: each line keeps its newline.
      def tokens(text) = text.to_s.split(/(?<=\n)/)

      # [type, joined value] runs, :del before :add in each changed run.
      def changes(a, b)
        ops = edit_script(a, b)
        runs = []
        ops.chunk_while { |x, y| (x[0] == :normal) == (y[0] == :normal) }.each do |group|
          if group.first[0] == :normal
            runs << [ :normal, group.map(&:last).join ]
          else
            dels = group.select { _1[0] == :del }
            adds = group.select { _1[0] == :add }
            runs << [ :del, dels.map(&:last).join ] if dels.any?
            runs << [ :add, adds.map(&:last).join ] if adds.any?
          end
        end
        runs
      end

      def edit_script(a, b)
        n = a.length
        m = b.length
        return a.map { [ :del, _1 ] } + b.map { [ :add, _1 ] } if n.zero? || m.zero? || n * m > MAX_CELLS

        table = Array.new(n + 1) { Array.new(m + 1, 0) }
        (n - 1).downto(0) do |i|
          (m - 1).downto(0) do |j|
            table[i][j] = a[i] == b[j] ? table[i + 1][j + 1] + 1 : [ table[i + 1][j], table[i][j + 1] ].max
          end
        end
        ops = []
        i = j = 0
        while i < n && j < m
          if a[i] == b[j]
            ops << [ :normal, a[i] ]
            i += 1
            j += 1
          elsif table[i + 1][j] >= table[i][j + 1]
            ops << [ :del, a[i] ]
            i += 1
          else
            ops << [ :add, b[j] ]
            j += 1
          end
        end
        ops + a[i..].map { [ :del, _1 ] } + b[j..].map { [ :add, _1 ] }
      end
    end
  end
end
