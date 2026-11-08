# frozen_string_literal: true

module Community
  module MagicuiCodeComparison
    # Two versions of one file side by side, "before" and "after", split by
    # a VS badge, each half a Poetry CodeBlock highlighted on the server.
    # The code carries Shiki's notation comments, which are read and
    # stripped: `// [!code ++]` and `// [!code --]` mark added and removed
    # lines, `// [!code highlight]` tints a line, and `// [!code focus]`
    # keeps a line sharp while the rest of its half dims and blurs until
    # the half is hovered or focused. A `:N` suffix covers N lines.
    #
    # Adapted from Magic UI's code-comparison (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The React version runs
    # Shiki in the browser after mount and picks a light or dark Shiki
    # theme; this one highlights through CodeBlock (rouge) in the render
    # and colours the code from the host theme's syntax palette.
    #
    # @example
    #   <%= magicui_code_comparison(before_code: old_source, after_code: new_source,
    #                               language: "typescript", filename: "middleware.ts") %>
    class Component < Poetry::Core::Component
      helper :magicui_code_comparison

      AGENT_RULES = [
        "before_code: and after_code: take Shiki notation comments at a line's end: [!code ++], [!code --], " \
        "[!code highlight], [!code focus], each with an optional :N line count; they are stripped from the display.",
        "Colours come from the theme: the syntax palette, success and destructive for diff lines; " \
        "highlight_color: takes any CSS colour for highlighted lines."
      ].freeze

      # A Shiki notation comment at the end of a line (matchAlgorithm v3).
      NOTATION = %r{\s*(?://|#|--|<!--|\{?/\*)\s*\[!code\s+(\+\+|--|highlight|hl|focus)(?::(\d+))?\]\s*(?:-->|\*/\}?)?\s*\z}

      # One half: the code as CodeBlock takes it, and what the notation marked.
      Side = Struct.new(:code, :diff, :highlighted, :focused, keyword_init: true)

      option :before_code, :string, required: true, doc: "The code before the change, with optional notation comments."
      option :after_code, :string, required: true, doc: "The code after the change, with optional notation comments."
      option :language, :string, default: "text", doc: "The lexer name (\"typescript\", \"ruby\", ...), as CodeBlock takes it."
      option :filename, :string, required: true, doc: "The file name shown over both halves."
      option :highlight_color, :string, doc: "Any CSS colour for [!code highlight] lines; a primary tint when omitted."

      part "magicui-code-comparison", "The bordered frame around both halves and the VS badge"
      part "magicui-code-comparison-grid", "The grid: one column, two from md up"
      part "magicui-code-comparison-panel", "One half: its header over its CodeBlock",
           states: {
             "data-side" => { condition: "always - which half", values: %w[before after] },
             "data-focus" => "a line in this half is marked [!code focus] - the others dim until hover or focus"
           }
      part "magicui-code-comparison-header", "A half's header: the file icon, the file name, before or after"
      part "magicui-code-comparison-badge", "The VS badge over the seam (md up)"

      private

      def sides = { before: parse(before_code), after: parse(after_code) }

      def root_attributes
        style = "--community-magicui-code-comparison-highlight: #{highlight_color}" if highlight_color.present?
        super({ "class" => css, "style" => style }.compact)
      end

      def panel_attributes(name, side)
        { "data-slot" => "magicui-code-comparison-panel", "data-side" => name.to_s,
          "data-focus" => (side.focused.any? ? "" : nil), "class" => css(:"panel_#{name}") }.compact
      end

      def side_label(name) = t("community.magicui_code_comparison.#{name}", default: name.to_s)

      # The half's CodeBlock, its focused lines stamped data-focused (CodeBlock
      # renders one code-block-line per source line, in order).
      def code_block(side)
        html = render Poetry::Ui::CodeBlock::Component.new(
          code: side.code, language: language, diff: side.diff, highlight_lines: side.highlighted,
          size: :sm, copy: false, label: filename, class: css(:code_block), content_class: css(:code_content)
        )
        return html if side.focused.empty?

        index = 0
        html.to_str.gsub('data-slot="code-block-line"') do |match|
          index += 1
          side.focused.include?(index) ? %(#{match} data-focused="") : match
        end.html_safe # rubocop:disable Rails/OutputSafety -- CodeBlock's own escaped output, one attribute added
      end

      # Reads the notation comments off each line: the cleaned code (diff
      # marked when any line is added or removed) and 1-based positions.
      def parse(source)
        marks = Hash.new { |hash, key| hash[key] = [] }
        lines = source.to_s.chomp.split("\n", -1)
        cleaned = lines.each_with_index.map do |line, index|
          match = line.match(NOTATION) or next line
          kind = { "hl" => "highlight" }.fetch(match[1], match[1])
          (match[2] || 1).to_i.times { marks[kind] << index + 1 + _1 }
          line.sub(NOTATION, "")
        end
        diff = marks["++"].any? || marks["--"].any?
        if diff
          cleaned = cleaned.each_with_index.map do |line, index|
            marker = if marks["++"].include?(index + 1) then "+" elsif marks["--"].include?(index + 1) then "-" else " " end
            marker + line
          end
        end
        Side.new(code: cleaned.join("\n"), diff:, highlighted: marks["highlight"], focused: marks["focus"])
      end
    end
  end
end
