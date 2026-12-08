# frozen_string_literal: true

module Community
  module ToolUiCodeDiff
    # The diff the card renders, worked out on the server: from two files
    # (a line LCS, three lines of context around each change, the unchanged
    # stretches between hunks counted) or from a unified patch (its @@
    # hunks read as they are). Each row is a Hash with :type (:context,
    # :add, :del or :gap), :old and :new line numbers, :text, :old_idx and
    # :new_idx into the side arrays the highlighter lexes, and :count for
    # a gap. From two files a gap also carries its :lines (context rows),
    # its :gap number and whether it opens (:first) or closes (:last) the
    # diff, so the page can unfold it; a stretch of one line is not
    # folded, as the original leaves it. A removed line and the added line
    # it pairs with also carry :marks, the stretches of their text that
    # differ. Adapted from
    # tool-ui's code-diff (MIT, Copyright (c) 2026 AgentbaseAI Inc.),
    # https://github.com/assistant-ui/assistant-ui.
    class Diff
      CONTEXT = 3
      # Above this many cells the LCS table is skipped: every old line is
      # removed and every new one added.
      MAX_CELLS = 4_000_000
      # Above this many cells a pair of lines is not read word by word.
      MAX_WORD_CELLS = 40_000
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
        skipped = []
        ops.each_with_index do |(type, old_no, new_no), i|
          text = type == :add ? @new_side[new_no - 1] : @old_side[old_no - 1]
          row = { type:, old: (old_no unless type == :add), new: (new_no unless type == :del), text:,
                  old_idx: (old_no - 1 unless type == :add), new_idx: (new_no - 1 unless type == :del) }
          next skipped << row unless keep[i]

          push_fold(skipped)
          skipped = []
          @rows << row
        end
        push_fold(skipped, last: true)
        mark_words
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
        mark_words
      end

      # The words that changed inside a line. A run of removed and added
      # lines is paired the way the split view pairs it, first with first,
      # and each row of a pair gets :marks: the [start, length] stretches
      # of its text that its partner lacks. A pair with no word in common
      # gets none, since all of it would be marked.
      def mark_words
        dels = []
        adds = []
        pair = lambda do
          dels.zip(adds).each { |del, add| mark_pair(del, add) if del && add }
          dels.clear
          adds.clear
        end
        rows.each do |row|
          case row[:type]
          when :del then dels << row
          when :add then adds << row
          else pair.call
          end
        end
        pair.call
      end

      def mark_pair(del, add)
        old_words = words(del[:text])
        new_words = words(add[:text])
        return if old_words.length * new_words.length > MAX_WORD_CELLS

        old_kept, new_kept = kept(old_words, new_words)
        return unless old_words.each_index.any? { old_kept[_1] && old_words[_1].match?(/\S/) }

        del[:marks] = stretches(old_words, old_kept)
        add[:marks] = stretches(new_words, new_kept)
      end

      # A line as words, runs of space and single marks of punctuation.
      def words(text) = text.to_s.scan(/[[:alnum:]_]+|\s+|[^[:alnum:]_\s]/)

      # Which words of each line the other has too, in order (an LCS).
      def kept(a, b)
        table = Array.new(a.length + 1) { Array.new(b.length + 1, 0) }
        (a.length - 1).downto(0) do |i|
          (b.length - 1).downto(0) do |j|
            table[i][j] = a[i] == b[j] ? table[i + 1][j + 1] + 1 : [ table[i + 1][j], table[i][j + 1] ].max
          end
        end
        in_a = Array.new(a.length, false)
        in_b = Array.new(b.length, false)
        i = 0
        j = 0
        while i < a.length && j < b.length
          if a[i] == b[j]
            in_a[i] = in_b[j] = true
            i += 1
            j += 1
          elsif table[i + 1][j] >= table[i][j + 1]
            i += 1
          else
            j += 1
          end
        end
        [ in_a, in_b ]
      end

      # The stretches of a line its partner lacks, as [start, length]. Two
      # with a single character kept between them read as one.
      def stretches(words, kept)
        found = []
        at = 0
        words.each_with_index do |word, index|
          unless kept[index]
            last = found.last
            if last && last[0] + last[1] == at
              last[1] += word.length
            else
              found << [ at, word.length ]
            end
          end
          at += word.length
        end
        found.each_with_object([]) do |(start, length), joined|
          last = joined.last
          if last && start - (last[0] + last[1]) == 1
            last[1] = start + length - last[0]
          else
            joined << [ start, length ]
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

      def push_fold(lines, last: false)
        return if lines.empty?
        return @rows << lines.first if lines.one?

        @folds = (@folds || 0) + 1
        @rows << { type: :gap, count: lines.length, lines:, gap: @folds, first: @rows.empty?, last: }
      end
    end
  end
end
