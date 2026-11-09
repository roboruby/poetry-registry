# frozen_string_literal: true

module Community
  module AssistantUiSyntaxHighlighter
    # The code surface of a markdown code block: Poetry's code block with no
    # copy button, no border, radius or background of its own, so the markdown
    # pre's surface shows through. Highlighting runs on the server (Rouge).
    # Like the original's Prism registration, only js, jsx, ts and tsx (all
    # one tsx grammar) and python are coloured; any other language renders
    # plain. Colours follow the theme's --syntax-* tokens.
    #
    # Adapted from assistant-ui's syntax-highlighter (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A markdown code part
    #   <%= assistant_ui_syntax_highlighter(code: part[:text], language: "tsx") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_syntax_highlighter

      LEXERS = {
        "js" => "tsx", "jsx" => "tsx", "ts" => "tsx", "tsx" => "tsx",
        "python" => "python"
      }.freeze

      AGENT_RULES = [
        "Highlighting needs gem \"rouge\" in the host Gemfile; without it the code renders plain, same markup.",
        "Only js, jsx, ts, tsx and python are coloured, as in the original; every other language renders plain."
      ].freeze

      option :code, :string, required: true, doc: "The source text; leading and trailing blank lines are trimmed."
      option :language, :string, default: "text", doc: "The fence language. js, jsx, ts, tsx and python are coloured; anything else is plain."

      part "assistant-ui-syntax-highlighter", "The root around the code block"

      private

      def lexer = LEXERS.fetch(language.to_s.downcase, "text")

      def code_options
        { code: code.to_s.strip, language: lexer, copy: false, label: t("community.assistant_ui_syntax_highlighter.label", default: "Code") }
      end
    end
  end
end
