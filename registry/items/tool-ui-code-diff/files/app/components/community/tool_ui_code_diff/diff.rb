# frozen_string_literal: true

module Community
  module ToolUiCodeDiff
    # The diff the card renders, worked out on the server: from two files
    # (a line LCS, three lines of context around each change, the unchanged
    # stretches between hunks counted) or from a unified patch (its @@
    # hunks read as they are). Each row is a Hash with :type (:context,
    # :add, :del or :gap), :old and :new line numbers, :text, :old_idx and
    # :new_idx into the side arrays the highlighter lexes, and :count for
    # a gap. Adapted from tool-ui's code-diff (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    class Diff
      CONTEXT = 3
      # Above this many cells the LCS table is skipped: every old line is
      # removed and every new one added.
      MAX_CELLS = 4_000_000
      HUNK = /\A@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@/

      attr_reader :rows, :old_side, :new_side, :additions, :deletions, :line_count

      def self.from_files(old_code, new_code) = new.tap { _1.send(:read_files, old_code, new_code) }
      def self.from_patch(patch) = new.tap { _1.send(:read_patch, patch) }

      def initialize
        @rows = []
        @old_side = []
        @new_side = []
      end

      # Rows paired for the split view: [left, right, gap] where a side is
      # nil when the other side has a line and this one has none.
      def split_rows
        out = []
        dels = []
        adds = []
        flush = lambda do
          [ dels.length, adds.length ].max.times { |i| out << [ dels[i], adds[i], nil ] }
          dels.clear
          adds.clear
        end
        rows.each do |row|
          case row[:type]
          when :del then dels << row
          when :add then adds << row
          else
            flush.call
            out << (row[:type] == :gap ? [ nil, nil, row ] : [ row, row, nil ])
          end
        end
        flush.call
        out
      end

      private

      def lines_of(code) = code.to_s.empty? ? [] : code.to_s.chomp.split("\n", -1)

      def read_files(old_code, new_code)
        @old_side = lines_of(old_code)
        @new_side = lines_of(new_code)
        ops = edit_script(@old_side, @new_side)
        @additions = ops.count { _1[0] == :add }
        @deletions = ops.count { _1[0] == :del }
        @line_count = ops.length
        keep = Array.new(ops.length, false)
        ops.each_with_index do |(type, *), i|
          next if type == :context

          ([ i - CONTEXT, 0 ].max..[ i + CONTEXT, ops.length - 1 ].min).each { keep[_1] = true }
        end
        skipped = 0
        ops.each_with_index do |(type, old_no, new_no), i|
          unless keep[i]
            skipped += 1
            next
          end
          push_gap(skipped)
          skipped = 0
          text = type == :add ? @new_side[new_no - 1] : @old_side[old_no - 1]
          @rows << { type:, old: (old_no unless type == :add), new: (new_no unless type == :del), text:,
                     old_idx: (old_no - 1 unless type == :add), new_idx: (new_no - 1 unless type == :del) }
        end
        push_gap(skipped)
      end

      # [type, old line number, new line number] per line, in order.
      def edit_script(a, b)
        prefix = 0
        prefix += 1 while prefix < a.length && prefix < b.length && a[prefix] == b[prefix]
        suffix = 0
        suffix += 1 while suffix < a.length - prefix && suffix < b.length - prefix && a[-1 - suffix] == b[-1 - suffix]
        mid_a = a[prefix...(a.length - suffix)]
        mid_b = b[prefix...(b.length - suffix)]
        ops = (0...prefix).map { [ :context, _1 + 1, _1 + 1 ] }
        middle(mid_a, mid_b).each do |type, i, j|
          ops << [ type, (prefix + i + 1 if i), (prefix + j + 1 if j) ]
        end
        (0...suffix).each do |k|
          ops << [ :context, a.length - suffix + k + 1, b.length - suffix + k + 1 ]
        end
        ops
      end

      # The LCS walk over the changed middle: [type, index in a, index in b].
      def middle(a, b)
        n = a.length
        m = b.length
        if n.zero? || m.zero? || n * m > MAX_CELLS
          return (0...n).map { [ :del, _1, nil ] } + (0...m).map { [ :add, nil, _1 ] }
        end

        table = Array.new(n + 1) { Array.new(m + 1, 0) }
        (n - 1).downto(0) do |i|
          row = table[i]
          below = table[i + 1]
          (m - 1).downto(0) do |j|
            row[j] = a[i] == b[j] ? below[j + 1] + 1 : [ below[j], row[j + 1] ].max
          end
        end
        ops = []
        i = 0
        j = 0
        while i < n && j < m
          if a[i] == b[j]
            ops << [ :context, i, j ]
            i += 1
            j += 1
          elsif table[i + 1][j] >= table[i][j + 1]
            ops << [ :del, i, nil ]
            i += 1
          else
            ops << [ :add, nil, j ]
            j += 1
          end
        end
        ops.concat((i...n).map { [ :del, _1, nil ] }, (j...m).map { [ :add, nil, _1 ] })
      end

      def read_patch(patch)
        lines = patch.to_s.split("\n")
        @line_count = lines.length
        @additions = 0
        @deletions = 0
        old_no = new_no = nil
        last_old = 0
        lines.each do |line|
          if (match = HUNK.match(line))
            old_no = match[1].to_i
            new_no = match[3].to_i
            push_gap(old_no - last_old - 1)
            next
          end
          next if old_no.nil? || line.start_with?("\\")

          case line[0]
          when "+"
            @additions += 1
            push_patch_row(:add, nil, new_no, line[1..].to_s)
            new_no += 1
          when "-"
            @deletions += 1
            push_patch_row(:del, old_no, nil, line[1..].to_s)
            last_old = old_no
            old_no += 1
          else
            push_patch_row(:context, old_no, new_no, line[1..].to_s)
            last_old = old_no
            old_no += 1
            new_no += 1
          end
        end
      end

      def push_patch_row(type, old_no, new_no, text)
        old_idx = (@old_side.push(text).length - 1 unless type == :add)
        new_idx = (@new_side.push(text).length - 1 unless type == :del)
        @rows << { type:, old: old_no, new: new_no, text:, old_idx:, new_idx: }
      end

      def push_gap(count)
        @rows << { type: :gap, count: } if count.positive?
      end
    end
  end
end
