# frozen_string_literal: true

require "erb"
require "set"

module Community
  module ReuiCodeBlock
    # The code block's engine, in Ruby: the lines a block draws and the
    # helpers that make them. Highlighting is Poetry's CodeBlock seam
    # (Poetry::Ui::CodeBlockHighlighter, rouge when the host bundles it, the
    # escaped text otherwise); everything else is read here: line specs
    # ("2-4,7"), notation comments ([!code ++]), marked words, indentation
    # folds, markdown fences, terminal colours and unified diffs.
    #
    # Adapted from ReUI's code-block-highlight (MIT, Copyright (c) 2025
    # Keenthemes Inc), https://github.com/keenthemes/reui.
    module Highlight
      # One drawn line. number is the displayed number (start_line: counted
      # in); html is its marked-up text; gutter replaces the number in the
      # gutter (a patch's "12 13"); the rest is its state.
      Line = Data.define(:number, :text, :html, :gutter, :highlighted, :diff, :level, :focused) do
        # The line's state as the original names it: highlighted, diff
        # (:add or :remove), level (:error, :warning, :info) and focused,
        # only those set.
        #
        # @return [Hash]
        def state = { highlighted:, diff:, level:, focused: }.select { |_key, value| value }
      end

      # One segment of a markdown string: prose (:text) or a fenced block
      # (:code), open while its closing fence has not arrived.
      MarkdownPart = Data.define(:type, :content, :language, :open) do
        def code? = type == :code
        def text? = type == :text
      end

      # One file of a unified patch: its path, its lines (old and new
      # numbers in the gutter, added and removed lines marked), its counts
      # and its hunks ({ header:, at: }).
      PatchFile = Data.define(:file, :lines, :added, :removed, :hunks)

      # The languages the block names, as the original's map.
      LANGUAGES = %w[
        bash c cpp csharp css diff docker go graphql html java javascript json jsx kotlin markdown php python
        ruby rust scss shell sql swift toml tsx typescript vue yaml
      ].freeze

      # Spellings a host is likely to pass.
      ALIASES = {
        "c++" => "cpp", "c#" => "csharp", "cs" => "csharp", "dockerfile" => "docker", "htm" => "html",
        "js" => "javascript", "jsonc" => "json", "md" => "markdown", "mdx" => "markdown", "py" => "python",
        "rb" => "ruby", "rs" => "rust", "sh" => "shell", "shellscript" => "shell", "ts" => "typescript",
        "yml" => "yaml", "zsh" => "shell"
      }.freeze

      # A saved file's extension by language.
      EXTENSIONS = {
        "bash" => "sh", "c" => "c", "cpp" => "cpp", "csharp" => "cs", "css" => "css", "diff" => "patch",
        "docker" => "dockerfile", "go" => "go", "graphql" => "graphql", "html" => "html", "java" => "java",
        "javascript" => "js", "json" => "json", "jsx" => "jsx", "kotlin" => "kt", "markdown" => "md",
        "php" => "php", "python" => "py", "ruby" => "rb", "rust" => "rs", "sql" => "sql", "swift" => "swift",
        "toml" => "toml", "tsx" => "tsx", "typescript" => "ts", "xml" => "xml", "yaml" => "yaml"
      }.freeze

      # A notation comment at the end of a line: the comment opener, the
      # notations, the closer.
      NOTATION_TRAILER = %r{\s*(?://|#|--|;{1,2}|%{1,2}|<!--|\{?/\*)\s*(?:\[!code\s[^\]]*\]\s*)+(?:-->|\*/\}?)?\s*\z}
      # One notation: its kind, then an optional count.
      NOTATION = /\[!code\s+(?<kind>highlight|hl|error|warning|\+\+|--|focus|word:[^\]:]+)(?::(?<count>\d+))?\]/
      # What the copy and download payloads take out, as the original does.
      STRIP_NOTATION = %r{\s*(?://|#|--|;|%|<!--|/\*)\s*\[!code[^\]]*\]\s*(?:-->|\*/)?\s*$}

      # The 16 terminal colours, by SGR slot.
      ANSI_SLOTS = %w[
        black red green yellow blue magenta cyan white
        bright-black bright-red bright-green bright-yellow bright-blue bright-magenta bright-cyan bright-white
      ].freeze
      # The original's dark palette, to place a 256-colour or truecolor
      # sequence on its nearest slot.
      ANSI_RGB = %w[
        a1a1aa f87171 4ade80 facc15 60a5fa c084fc 22d3ee e4e4e7
        71717a fca5a5 86efac fde047 93c5fd d8b4fe 67e8f9 fafafa
      ].map { |hex| hex.scan(/../).map { _1.to_i(16) } }.freeze
      SGR = /\e\[([0-9;]*)m/
      OTHER_ESCAPES = /\e(?:\[(?![0-9;]*m)[0-9;?]*[A-Za-z]|\][^\a]*(?:\a|\e\\)|[()][0-9A-B])/

      module_function

      # The language the block names, an alias resolved; nil when the
      # original does not know it.
      #
      # @param language [String, Symbol, nil]
      # @return [String, nil]
      def resolve_language(language)
        return nil if language.blank?

        normalized = language.to_s.strip.downcase
        resolved = ALIASES.fetch(normalized, normalized)
        LANGUAGES.include?(resolved) ? resolved : nil
      end

      # Source line numbers from [2, 3] or "2-4,7". Total: a reversed range,
      # a bound under 1 or anything else unreadable adds nothing.
      #
      # @param spec [Array<Integer>, String, nil]
      # @return [Set<Integer>]
      def parse_line_spec(spec)
        out = Set.new
        return out if spec.blank?

        if spec.is_a?(Array) || spec.is_a?(Set)
          spec.each { |value| out << value if value.is_a?(Integer) && value.positive? }
          return out
        end

        spec.to_s.split(",").each do |part|
          part = part.strip
          if (range = part.match(/\A(\d+)\s*-\s*(\d+)\z/))
            from, to = range[1].to_i, range[2].to_i
            (from..to).each { out << _1 } if from.positive? && to >= from
          elsif part.match?(/\A\d+\z/) && part.to_i.positive?
            out << part.to_i
          end
        end
        out
      end

      # Line endings as LF.
      def normalize(code) = code.to_s.gsub(/\r\n?/, "\n")

      # The code without its [!code ...] comments: what Copy and Download
      # write.
      #
      # @param code [String]
      # @return [String]
      def strip_notation_comments(code)
        normalize(code).split("\n", -1).map { |line| line.sub(STRIP_NOTATION, "") }.join("\n")
      end

      # The block's lines from its code. Notation (with notation: true) is
      # read first and taken out; then each line is highlighted, its marked
      # words wrapped, and its state set from the specs, which win over the
      # notation.
      #
      # @return [Array<Line>]
      def lines_for(code, language:, highlight: true, start_line: 1, highlighted_lines: nil, highlighted_words: nil,
                    focused_lines: nil, diff: nil, line_levels: nil, notation: false, word_class: "")
        source = normalize(code)
        marks = {}
        source, marks = read_notation(source) if notation
        texts = source.split("\n", -1)
        texts = [ "" ] if texts.empty?
        resolved = resolve_language(language)
        htmls = highlighted_html(texts, highlight && resolved ? resolved : nil)
        words = word_ranges(source, Array(highlighted_words) + Array(marks[:words]))
        specs = line_states(highlighted_lines:, focused_lines:, diff:, line_levels:)

        offset = 0
        texts.each_with_index.map do |text, index|
          source_number = index + 1
          html = wrap_words(htmls[index], ranges_on_line(words, offset, text.length), word_class)
          offset += text.length + 1
          notation_state = marks.dig(:lines, index) || {}
          Line.new(number: start_line + index, text:, html:, gutter: nil,
                   highlighted: specs[:highlighted].include?(source_number) || notation_state[:highlighted] || false,
                   diff: diff_for(specs, source_number) || notation_state[:diff],
                   level: level_for(specs, source_number) || notation_state[:level],
                   focused: specs[:focused].include?(source_number) || notation_state[:focused] || false)
        end
      end

      # Lines a host passed (from parse_unified_diff, ansi_to_lines, or
      # hashes of number:, text:, html:, gutter: and state keys), as Line.
      #
      # @param given [Array<Line, Hash>]
      # @param start_line [Integer]
      # @return [Array<Line>]
      def coerce_lines(given, start_line: 1)
        Array(given).each_with_index.map do |line, index|
          next line if line.is_a?(Line)

          hash = line.to_h.transform_keys(&:to_sym)
          state = (hash[:state] || {}).to_h.transform_keys(&:to_sym).merge(hash.slice(:highlighted, :diff, :level, :focused))
          text = hash[:text].to_s
          Line.new(number: (hash[:number] || (start_line + index)).to_i, text:,
                   html: hash[:html] ? hash[:html].to_s.html_safe : ERB::Util.html_escape(text), # rubocop:disable Rails/OutputSafety -- a host's own markup
                   gutter: hash[:gutter]&.to_s, highlighted: state[:highlighted] ? true : false,
                   diff: state[:diff]&.to_sym, level: state[:level]&.to_sym, focused: state[:focused] ? true : false)
        end
      end

      # Fold regions from indentation (a tab is two columns): a line opens a
      # region when the next non-blank line is indented deeper, and the
      # region runs to the last line before the indentation returns. Source
      # numbered, sorted by start.
      #
      # @param lines [Array<Line>]
      # @param start_line [Integer]
      # @return [Array<Range>]
      def fold_regions(lines, start_line: 1)
        regions = []
        stack = []
        previous = nil
        lines.each do |line|
          next if line.text.strip.empty?

          own = line.text[/\A[ \t]*/].gsub("\t", "  ").length
          while stack.any? && own <= stack.last[:indent]
            open = stack.pop
            regions << (open[:start]..open[:last]) if open[:last] > open[:start]
          end
          stack.each { |open| open[:last] = line.number }
          stack.push({ start: previous[:number], indent: previous[:indent], last: line.number }) if previous && own > previous[:indent]
          previous = { number: line.number, indent: own }
        end
        while (open = stack.pop)
          regions << (open[:start]..open[:last]) if open[:last] > open[:start]
        end
        offset = start_line - 1
        regions.map { |region| (region.begin - offset)..(region.end - offset) }.sort_by(&:begin)
      end

      # Splits markdown into prose and fenced code. A fence still open at
      # the end (a reply mid-stream) comes back as code with open: true.
      # The closing fence repeats the opener's character at least as many
      # times, as CommonMark has it.
      #
      # @param markdown [String]
      # @return [Array<MarkdownPart>]
      def markdown_fences(markdown)
        parts = []
        buffer = []
        fence_open = false
        opener = ""
        language = nil
        flush_text = lambda do
          text = buffer.join("\n").strip
          parts << MarkdownPart.new(type: :text, content: text, language: nil, open: false) if text.present?
          buffer = []
        end
        flush_code = lambda do |open|
          parts << MarkdownPart.new(type: :code, content: buffer.join("\n"), language:, open:)
          buffer = []
          language = nil
        end

        markdown.to_s.split("\n", -1).each do |line|
          fence = line.match(/\A\s*(`{3,}|~{3,})([\w+#-]*)\s*\z/)
          if fence && !fence_open
            flush_text.call
            fence_open = true
            opener = fence[1]
            language = fence[2].presence
          elsif fence && fence[1][0] == opener[0] && fence[1].length >= opener.length && fence[2].empty?
            flush_code.call(false)
            fence_open = false
          else
            buffer << line
          end
        end
        fence_open ? flush_code.call(true) : flush_text.call
        parts
      end

      # A git diff or unified patch as one PatchFile per file: context,
      # removed and added lines with their old and new numbers in the
      # gutter, each hunk's header as an info line. The text is plain: a
      # patch reads by its tints.
      #
      # @param patch [String]
      # @return [Array<PatchFile>]
      def parse_unified_diff(patch)
        files = []
        current = nil
        old_number = new_number = 0
        width = 4
        pad = ->(value) { (value.nil? ? "" : value.to_s).rjust(width) }
        push = lambda do |text, gutter, diff: nil, level: nil|
          current[:lines] << Line.new(number: current[:lines].length + 1, text:, html: ERB::Util.html_escape(text),
                                      gutter:, highlighted: false, diff:, level:, focused: false)
        end

        normalize(patch).split("\n", -1).each do |raw|
          header = raw.match(%r{\Adiff --git a/(.+) b/(.+)\z}) || raw.match(%r{\A\+\+\+ (?:b/)?(.+)\z})
          if header
            name = header.captures.last
            if name != "/dev/null" && (current.nil? || current[:file] != name)
              current = { file: name, lines: [], added: 0, removed: 0, hunks: [] }
              files << current
            end
            next
          end
          next if raw.match?(/\A(---|index |old mode|new mode|new file|deleted file|similarity|rename |Binary )/)

          if (hunk = raw.match(/\A@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@(.*)\z/)) && current
            old_number = hunk[1].to_i
            new_number = hunk[3].to_i
            width = [ (old_number + hunk[2].to_i).to_s.length, (new_number + hunk[4].to_i).to_s.length, 2 ].max
            current[:hunks] << { header: raw, at: current[:lines].length + 1 }
            push.call(hunk[5].strip.presence || raw, "#{"·".rjust(width)} #{"·".rjust(width)}", level: :info)
            next
          end
          next if current.nil?

          if raw.start_with?("+")
            push.call(raw[1..], "#{pad.call(nil)} #{pad.call(new_number)}", diff: :add)
            new_number += 1
            current[:added] += 1
          elsif raw.start_with?("-")
            push.call(raw[1..], "#{pad.call(old_number)} #{pad.call(nil)}", diff: :remove)
            old_number += 1
            current[:removed] += 1
          elsif raw.start_with?(" ") || raw.empty?
            next if current[:lines].empty? && raw.empty?

            push.call(raw[1..].to_s, "#{pad.call(old_number)} #{pad.call(new_number)}")
            old_number += 1
            new_number += 1
          end
        end
        files.map { |file| PatchFile.new(**file) }
      end

      # Terminal output with SGR colour codes as lines: the 16 colours by
      # slot (data-ansi, coloured by the item's stylesheet from the theme's
      # tokens), 256-colour and truecolor sequences on their nearest slot,
      # bold, italic and underline. Backgrounds and cursor moves are
      # dropped.
      #
      # @param text [String]
      # @param start_line [Integer]
      # @return [Array<Line>]
      def ansi_to_lines(text, start_line: 1)
        normalize(text).gsub(OTHER_ESCAPES, "").split("\n", -1).each_with_index.map do |raw, index|
          style = {}
          plain = +""
          html = +""
          last = 0
          flush = lambda do |content|
            next if content.empty?

            plain << content
            escaped = ERB::Util.html_escape(content)
            attributes = []
            attributes << %(data-ansi="#{style[:color]}") if style[:color]
            %i[bold italic underline].each { |flag| attributes << %(data-ansi-#{flag}="") if style[flag] }
            html << (attributes.empty? ? escaped : %(<span #{attributes.join(" ")}>#{escaped}</span>))
          end
          raw.scan(SGR) do
            match = Regexp.last_match
            flush.call(raw[last...match.begin(0)])
            last = match.end(0)
            apply_sgr(style, (match[1].presence || "0").split(";").map(&:to_i))
          end
          flush.call(raw[last..].to_s)
          Line.new(number: start_line + index, text: plain, html: html.html_safe, gutter: nil, # rubocop:disable Rails/OutputSafety -- escaped above
                   highlighted: false, diff: nil, level: nil, focused: false)
        end
      end

      # -- internals ---------------------------------------------------

      # One SGR sequence's parameters, applied to the running style.
      def apply_sgr(style, params)
        index = 0
        while index < params.length
          code = params[index]
          case code
          when 0 then style.clear
          when 1 then style[:bold] = true
          when 3 then style[:italic] = true
          when 4 then style[:underline] = true
          when 22 then style.delete(:bold)
          when 23 then style.delete(:italic)
          when 24 then style.delete(:underline)
          when 39 then style.delete(:color)
          when 30..37 then style[:color] = ANSI_SLOTS[code - 30]
          when 90..97 then style[:color] = ANSI_SLOTS[code - 82]
          when 38
            if params[index + 1] == 5
              style[:color] = ANSI_SLOTS[nearest_slot(ansi256(params[index + 2].to_i))]
              index += 2
            elsif params[index + 1] == 2
              style[:color] = ANSI_SLOTS[nearest_slot(params[index + 2, 3].map(&:to_i))]
              index += 4
            end
          when 48 then index += params[index + 1] == 5 ? 2 : 4 if [ 2, 5 ].include?(params[index + 1])
          end
          index += 1
        end
      end

      # An xterm 256-colour index as RGB.
      def ansi256(value)
        return ANSI_RGB[value] if value < 16
        return Array.new(3, 8 + ((value - 232) * 10)) if value >= 232

        cube = [ 0, 95, 135, 175, 215, 255 ]
        n = value - 16
        [ cube[n / 36], cube[(n / 6) % 6], cube[n % 6] ]
      end

      # The slot whose colour is nearest an RGB triple.
      def nearest_slot(rgb)
        rgb = Array(rgb).fill(0, rgb.length...3)
        ANSI_RGB.each_index.min_by { |slot| ANSI_RGB[slot].zip(rgb).sum { |a, b| (a - b)**2 } }
      end

      # One html fragment per line: Poetry's highlighter for a language it
      # can read, the escaped text otherwise.
      def highlighted_html(texts, language)
        if language && defined?(Poetry::Ui::CodeBlockHighlighter)
          Poetry::Ui::CodeBlockHighlighter.highlight_lines(texts, language:)
        else
          texts.map { ERB::Util.html_escape(_1) }
        end
      end

      # The specs' line sets.
      def line_states(highlighted_lines:, focused_lines:, diff:, line_levels:)
        diff = (diff || {}).to_h.transform_keys(&:to_sym)
        levels = (line_levels || {}).to_h.transform_keys(&:to_sym)
        { highlighted: parse_line_spec(highlighted_lines), focused: parse_line_spec(focused_lines),
          added: parse_line_spec(diff[:added]), removed: parse_line_spec(diff[:removed]),
          error: parse_line_spec(levels[:error]), warning: parse_line_spec(levels[:warning]),
          info: parse_line_spec(levels[:info]) }
      end

      def diff_for(specs, number)
        return :add if specs[:added].include?(number)

        :remove if specs[:removed].include?(number)
      end

      def level_for(specs, number) = %i[info warning error].reverse.find { |level| specs[level].include?(number) }

      # Notation comments read and taken out: the code without them, and per
      # kept line its highlighted, diff, focused and level marks, with the
      # marked words. A comment alone on its line marks the line after it.
      def read_notation(code)
        kept = []
        marks = Hash.new { |hash, key| hash[key] = [] }
        pending = []
        code.split("\n", -1).each do |line|
          found = NOTATION_TRAILER.match(line)
          notations = found ? found[0].scan(NOTATION) : []
          text = found ? line[0...found.begin(0)] : line
          if found && text.strip.empty?
            pending.concat(notations)
            next
          end
          index = kept.size
          (pending + notations).each do |kind, count|
            span = kind.start_with?("word:") && count.nil? ? Float::INFINITY : [ count.to_i, 1 ].max
            marks[index] << [ kind, span ]
          end
          pending = []
          kept << text
        end

        lines = {}
        words = []
        marks.each do |index, list|
          list.each do |kind, span|
            if kind.start_with?("word:")
              last = span == Float::INFINITY ? kept.length : index + span
              words << { word: kind.delete_prefix("word:"), lines: ((index + 1)..last).to_a }
              next
            end
            (index...(index + span)).each do |target|
              state = (lines[target] ||= {})
              case kind
              when "highlight", "hl" then state[:highlighted] = true
              when "++" then state[:diff] = :add
              when "--" then state[:diff] = :remove
              when "focus" then state[:focused] = true
              when "error", "warning"
                state[:highlighted] = true
                state[:level] = kind.to_sym
              end
            end
          end
        end
        [ kept.join("\n"), { lines:, words: } ]
      end

      # The character ranges of the marked words in the whole code: every
      # occurrence on the lines its entry allows, a match that overlaps an
      # earlier one dropped.
      def word_ranges(code, entries)
        return [] if entries.empty?

        starts = [ 0 ]
        code.each_char.with_index { |char, index| starts << (index + 1) if char == "\n" }
        line_at = ->(offset) { starts.rindex { _1 <= offset } + 1 }
        taken = []
        entries.each do |entry|
          entry = entry.to_h.transform_keys(&:to_sym) if entry.is_a?(Hash)
          word = entry.is_a?(Hash) ? entry[:word].to_s : entry.to_s
          next if word.empty?

          limit = entry.is_a?(Hash) ? parse_line_spec(entry[:lines]) : Set.new
          from = code.index(word)
          while from
            to = from + word.length
            within = limit.empty? || limit.include?(line_at.call(from))
            taken << [ from, to ] if within && taken.none? { |start, finish| from < finish && to > start }
            from = code.index(word, to)
          end
        end
        taken.sort
      end

      # The word ranges that fall on one line, relative to its start.
      def ranges_on_line(ranges, offset, length)
        ranges.filter_map do |start, finish|
          next if finish <= offset || start >= offset + length

          [ [ start - offset, 0 ].max, [ finish - offset, length ].min ]
        end
      end

      # A line's html with its marked words wrapped. The html is read as
      # pieces, a tag of the highlighter's or a run of text, and each run
      # inside a word is wrapped on its own, so every tag stays paired.
      def wrap_words(html, ranges, word_class)
        return html if ranges.empty?

        out = +""
        at = 0
        open_run = false
        String.new(html).scan(/<[^>]*>|&[#\w]+;|[^<&]/m) do |piece|
          if piece.start_with?("<") && piece.length > 1
            if open_run
              out << "</span>"
              open_run = false
            end
            out << piece
            next
          end
          inside = ranges.any? { |start, finish| at >= start && at < finish }
          if inside && !open_run
            out << %(<span data-slot="reui-code-block-word" class="#{word_class}">)
            open_run = true
          elsif !inside && open_run
            out << "</span>"
            open_run = false
          end
          out << piece
          at += 1
          ends = ranges.any? { |_start, finish| at == finish }
          if ends && open_run
            out << "</span>"
            open_run = false
          end
        end
        out << "</span>" if open_run
        out.html_safe # rubocop:disable Rails/OutputSafety -- the highlighter's escaped markup and the wrap's own tags
      end
    end
  end
end
