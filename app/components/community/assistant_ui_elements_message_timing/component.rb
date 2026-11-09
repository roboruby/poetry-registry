# frozen_string_literal: true

module Community
  module AssistantUiElementsMessageTiming
    # A row of small monospace stats under a message (time to first token,
    # tokens per second, total time, cost). While the message streams the
    # values take the live accent; settled, they are muted.
    #
    # Adapted from @assistant-ui/elements-message-timing (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_message_timing(stats: [{ label: "ttft", value: "380ms" }], streaming: false) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_message_timing

      SURFACES = Community::AssistantUiElementsSurfacesHelper

      AGENT_RULES = [
        "stats: are hashes {label:, value:} of strings; empty renders the empty root.",
        "streaming: true gives the values the live accent; the server sets data-streaming and re-renders when streaming ends."
      ].freeze

      option :stats, ActiveModel::Type::Value.new, default: [], doc: "Stats {label:, value:}, in order."
      option :streaming, :boolean, default: false, doc: "Whether the message is still streaming."

      part "assistant-ui-elements-message-timing", "The row root"
      part "assistant-ui-elements-message-timing-stat", "One label and value"
      part "assistant-ui-elements-message-timing-label", "A stat's label"
      part "assistant-ui-elements-message-timing-value", "A stat's value"

      def items
        Array(stats).map { |stat| stat.to_h.symbolize_keys }
      end

      private

      def mono = SURFACES::MONO
      def live = SURFACES::LIVE
      def value_tone = streaming ? live : "text-muted-foreground"
    end
  end
end
