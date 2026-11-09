# frozen_string_literal: true

module Community
  module AssistantUiShikiHighlighter
    # The adapter between a Markdown renderer and the Shiki highlighter: it
    # takes a code fence and the message part the fence sits in, and draws the
    # code through assistant_ui_elements_shiki_highlighter with streaming: set
    # from the part. A part whose status is "running" renders the code plain in
    # the same container; a complete part, an error part or no part at all
    # renders it highlighted. The original's node, components and theme options
    # are not taken (colours follow the --syntax-* tokens).
    #
    # The part is a hash, symbol or string keys: { id:, type: "text", text:, status: "running" | "complete" | "error" }.
    #
    # Adapted from assistant-ui's shiki-highlighter (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example In a host's Markdown renderer, from the code-block handler
    #   <%= assistant_ui_shiki_highlighter(code: fence_source, language: fence_lang, part: part) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_shiki_highlighter

      AGENT_RULES = [
        "code: is the fence source without the ``` lines; language: is its info string.",
        "part: is the message part holding the fence; status \"running\" renders plain, anything else (or no part) highlighted."
      ].freeze

      option :code, :string, default: "", doc: "The fence source, without the ``` lines."
      option :language, :string, default: "text", doc: "The lexer name, such as ruby or typescript."
      option :part, ActiveModel::Type::Value.new, doc: "The message part the fence sits in; its status decides whether the code is still streaming."
      option :highlight_lines, ActiveModel::Type::Value.new, doc: "1-based line positions to tint."

      part "assistant-ui-shiki-highlighter", "The root (the base highlighter's root keeps its assistant-ui-elements-shiki-highlighter names)"

      # The base highlighter with streaming taken from the part.
      # @api private
      def call
        render Community::AssistantUiElementsShikiHighlighter::Component.new(
          code: code.to_s, language: language, highlight_lines: highlight_lines,
          streaming: streaming?, class: @html_attributes[:class]
        )
      end

      private

      def streaming?
        return false if part.blank?

        part.to_h.with_indifferent_access[:status].to_s == "running"
      end
    end
  end
end
