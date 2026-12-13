# frozen_string_literal: true

module Community
  module KiboUiCodeBlock
    # Reads the notation comments a file's code may carry
    # (`// [!code highlight]`, `# [!code ++]`, `<!-- [!code --] -->`) and
    # returns the code without them, the lines to highlight and each line's
    # diff mark. A comment at the end of a line marks that line; a comment
    # alone on its line marks the line after it and the comment's line is
    # dropped. `:N` after a notation marks N lines from there.
    #
    # highlight, hl, error and warning highlight a line; ++ and -- mark it
    # added or removed. focus and word:X are read and dropped: the code
    # block draws neither.
    #
    # Adapted from Kibo UI's code-block (MIT, Copyright (c) 2023 Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo, which reads the
    # same notation while it highlights.
    module Notation
      # One notation: its kind, then an optional count.
      NOTATION = /\[!code\s+(?<kind>highlight|hl|error|warning|\+\+|--|focus|word:[^\]]*?)(?::(?<count>\d+))?\]/
      # A comment holding only notations, at the end of a line.
      TRAILER = %r{\s*(?://|#|--|;{1,2}|%{1,2}|<!--|\{?/\*)\s*(?:\[!code\s[^\]]*\]\s*)+(?:-->|\*/\}?)?\s*\z}
      HIGHLIGHT = %w[highlight hl error warning].freeze
      DIFF = { "++" => "+", "--" => "-" }.freeze

      # The code read: the text shown, the 1-based lines to highlight, and
      # a diff mark per line ("+", "-" or " ") when any line has one.
      Result = Data.define(:code, :highlight_lines, :diff_marks) do
        # Whether any line is marked added or removed.
        def diff? = diff_marks.any? { |mark| mark != " " }

        # The code as a unified diff: each line after its mark (a final
        # newline stays one).
        def diff_code
          marked = code.chomp("\n").split("\n", -1).each_with_index.map { |line, index| "#{diff_marks[index]}#{line}" }
          marked.join("\n") + (code.end_with?("\n") ? "\n" : "")
        end
      end

      module_function

      # @param code [String]
      # @return [Result]
      def read(code)
        lines = []
        marks = Hash.new { |hash, key| hash[key] = [] }
        pending = []
        code.to_s.split("\n", -1).each do |line|
          found = TRAILER.match(line)
          notations = found ? found[0].scan(NOTATION) : []
          text = found ? line[0...found.begin(0)] : line
          if found && text.strip.empty?
            pending.concat(notations)
            next
          end

          index = lines.size
          (pending + notations).each do |kind, count|
            [ count.to_i, 1 ].max.times { |offset| marks[index + offset] << kind }
          end
          pending = []
          lines << text
        end

        Result.new(code: lines.join("\n"),
                   highlight_lines: lines.each_index.select { |index| marks[index].intersect?(HIGHLIGHT) }.map(&:succ),
                   diff_marks: lines.each_index.map { |index| DIFF[marks[index].find { |kind| DIFF.key?(kind) }] || " " })
      end
    end
  end
end
