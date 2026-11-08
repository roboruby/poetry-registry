# frozen_string_literal: true

module Community
  module AssistantUiMermaidDiagram
    # The adapter between a Markdown renderer and the Mermaid diagram: it
    # takes the source of a ```mermaid fence and the message part the fence
    # sits in, and draws the diagram through assistant_ui_elements_mermaid_diagram,
    # with streaming: set from the part. A part whose status is "running" shows
    # the base's skeleton; a complete part, an error part or no part at all
    # shows the diagram. The zoom view belongs to the base.
    #
    # The part is a hash, symbol or string keys: { id:, type: "text", text:, status: "running" | "complete" | "error" }.
    #
    # Adapted from assistant-ui's mermaid-diagram (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example In a host's Markdown renderer, for a ```mermaid fence
    #   <%= assistant_ui_mermaid_diagram(code: fence_source, part: part) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_mermaid_diagram

      AGENT_RULES = [
        "code: is the Mermaid source of the fence, without the ``` lines.",
        "part: is the message part holding the fence; status \"running\" shows the skeleton, anything else (or no part) shows the diagram."
      ].freeze

      option :code, :string, default: "", doc: "The Mermaid source, without the ``` fence."
      option :part, ActiveModel::Type::Value.new, doc: "The message part the fence sits in; its status decides whether the diagram is still streaming."

      part "assistant-ui-mermaid-diagram", "The root (the base diagram's root keeps its assistant-ui-elements-mermaid-diagram names)"

      # The base diagram with streaming taken from the part.
      # @api private
      def call
        render Community::AssistantUiElementsMermaidDiagram::Component.new(
          code: code.to_s, streaming: streaming?, class: @html_attributes[:class]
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
