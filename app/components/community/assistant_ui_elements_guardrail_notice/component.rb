# frozen_string_literal: true

module Community
  module AssistantUiElementsGuardrailNotice
    # A refusal in its own shape: a shield tile, the title, the policy that
    # applied in mono, a sentence of explanation and, when there are any,
    # "try instead" alternatives. With pick_url: the alternatives are buttons
    # in one form posting the chosen text as `alternative`; without it they
    # are plain text, as the original without onPick.
    #
    # Adapted from assistant-ui/elements-guardrail-notice (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_guardrail_notice(title: "Output withheld", explanation: "...", policy: "ip.verbatim") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_guardrail_notice

      AGENT_RULES = [
        "alternatives: is a list of strings; pick_url: makes each a submit button posting `alternative`."
      ].freeze

      option :title, :string, required: true, doc: "What was refused."
      option :explanation, :string, required: true, doc: "Why, in a sentence."
      option :policy, :string, required: true, doc: "The policy id, shown in mono."
      option :alternatives, ActiveModel::Type::Value.new, default: [], doc: "Strings to offer instead."
      option :pick_url, :string, doc: "Where a chosen alternative posts; without it they are plain text."

      part "assistant-ui-elements-guardrail-notice", "The notice"
      part "assistant-ui-elements-guardrail-notice-icon", "The shield tile"
      part "assistant-ui-elements-guardrail-notice-title", "The title"
      part "assistant-ui-elements-guardrail-notice-policy", "The policy id"
      part "assistant-ui-elements-guardrail-notice-explanation", "The explanation"
      part "assistant-ui-elements-guardrail-notice-alternatives", "The alternatives column"
      part "assistant-ui-elements-guardrail-notice-alternative", "One alternative"

      private

      def choices = Array(alternatives).map(&:to_s)
    end
  end
end
