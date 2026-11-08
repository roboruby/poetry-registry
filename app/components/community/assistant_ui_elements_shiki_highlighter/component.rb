# frozen_string_literal: true

module Community
  module AssistantUiElementsShikiHighlighter
    # Highlighted code under a markdown code header: the Poetry code block
    # without its copy button, restyled flush to the header above it
    # (square top corners, no top border). The code is highlighted on the
    # server; colours follow the theme's --syntax-* tokens. With streaming:
    # the same container renders the code plain, so settling is a colour
    # change and not a layout shift.
    #
    # Adapted from assistant-ui's elements-shiki-highlighter (MIT, Copyright
    # (c) 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A reply's code part
    #   <%= assistant_ui_elements_shiki_highlighter(code: part[:text], language: "ruby", highlight_lines: [2]) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_shiki_highlighter

      AGENT_RULES = [
        "Highlighting needs gem \"rouge\" in the host Gemfile; without it the code renders plain, same markup.",
        "code: is trimmed. highlight_lines: are 1-based. streaming: true renders plain text while the part is still arriving."
      ].freeze

      option :code, :string, required: true, doc: "The source text; leading and trailing whitespace is trimmed."
      option :language, :string, default: "text", doc: "The lexer name, such as ruby or typescript; unknown names render plain."
      option :highlight_lines, ActiveModel::Type::Value.new, doc: "1-based line positions to tint."
      option :streaming, :boolean, default: false, doc: "Renders the code plain while it is still arriving, in the same container."

      part "assistant-ui-elements-shiki-highlighter", "The root around the code block; data-streaming while plain"

      private

      def root_data = streaming ? { streaming: true } : {}

      def lexer = streaming ? "text" : language.presence || "text"

      def lines = streaming ? nil : Array(highlight_lines).map(&:to_i).presence

      def code_options
        { code: code.to_s.strip, language: lexer, highlight_lines: lines, copy: false, label: t("community.assistant_ui_elements_shiki_highlighter.label", default: "Code") }.compact
      end
    end
  end
end
