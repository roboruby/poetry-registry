# frozen_string_literal: true

module Community
  module AssistantUiElementsStoppedRun
    # A run the person stopped: the half-written text with a caret, a reason
    # chip, and Continue / Discard buttons. With continue_url: / discard_url:
    # each button is a POST form; absent, it renders as a plain button.
    #
    # Adapted from @assistant-ui/elements-stopped-run (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_stopped_run(words: %w[Half a sentence], reason: "stopped by you", continue_url: "/messages/m1/continue") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_stopped_run

      SURFACES = Community::AssistantUiElementsSurfacesHelper

      AGENT_RULES = [
        "words: array of strings, joined with single spaces.",
        "continue_url: / discard_url: absent renders the button without a form."
      ].freeze

      option :words, ActiveModel::Type::Value.new, default: [], doc: "The words written before the stop."
      option :reason, :string, default: "", doc: "Why it stopped, shown in the chip."
      option :continue_url, :string, default: nil, doc: "POST target for Continue; absent renders a plain button."
      option :discard_url, :string, default: nil, doc: "POST target for Discard; absent renders a plain button."
      option :id, :string, default: nil, doc: "DOM id of the root (the message's, e.g. message_m1)."

      part "assistant-ui-elements-stopped-run", "The root"
      part "assistant-ui-elements-stopped-run-text", "The written text"
      part "assistant-ui-elements-stopped-run-caret", "The caret"
      part "assistant-ui-elements-stopped-run-reason", "The reason chip"
      part "assistant-ui-elements-stopped-run-actions", "The button row"
      part "assistant-ui-elements-stopped-run-continue", "The Continue button"
      part "assistant-ui-elements-stopped-run-discard", "The Discard button"

      def text = Array(words).join(" ")

      private

      def field = SURFACES::FIELD
      def mono = SURFACES::MONO
    end
  end
end
