# frozen_string_literal: true

module Community
  module AssistantUiElementsTypingIndicator
    # Three bouncing dots that say the assistant is writing: a paper pill
    # (variant "bubble") or just the dots row (variant "bare").
    #
    # Adapted from @assistant-ui/elements-typing-indicator (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_typing_indicator(variant: "bare") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_typing_indicator

      SURFACES = Community::AssistantUiElementsSurfacesHelper

      AGENT_RULES = [
        "variant: \"bubble\" (default, a paper pill) or \"bare\" (the dots row alone).",
        "The dots animate with CSS only; reduced motion leaves them still."
      ].freeze

      option :variant, :string, default: "bubble", doc: "\"bubble\" or \"bare\"."

      part "assistant-ui-elements-typing-indicator-dots", "The status row holding the dots (bubble variant)"
      part "assistant-ui-elements-typing-indicator-dot", "One dot"

      def bare? = variant.to_s == "bare"

      private

      def paper = SURFACES::PAPER
    end
  end
end
