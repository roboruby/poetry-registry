# frozen_string_literal: true

module Community
  module AssistantUiElementsMessageQueue
    # The message being worked on, then the follow-ups queued behind it as a
    # numbered list that sends when it finishes. With cancel_url: each queued
    # message gets a remove button (a DELETE form carrying message_id).
    #
    # Adapted from @assistant-ui/elements-message-queue (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_message_queue(running: "Searching flights", queued: [{ id: "q1", text: "Then book" }], cancel_url: "/queue") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_message_queue

      SURFACES = Community::AssistantUiElementsSurfacesHelper

      AGENT_RULES = [
        "queued: are hashes {id:, text:}; each item's DOM id is queued_message_<id>.",
        "cancel_url: absent renders no remove buttons; present, each is a DELETE form with a hidden message_id."
      ].freeze

      option :running, ActiveModel::Type::Value.new, default: "", doc: "Text of the message being worked on."
      option :queued, ActiveModel::Type::Value.new, default: [], doc: "Waiting messages {id:, text:}, in order."
      option :cancel_url, :string, default: nil, doc: "DELETE target for removing a queued message; absent hides the buttons."

      part "assistant-ui-elements-message-queue", "The queue root"
      part "assistant-ui-elements-message-queue-running", "The running card"
      part "assistant-ui-elements-message-queue-live", "The pulsing live dot"
      part "assistant-ui-elements-message-queue-summary", "The queued count row"
      part "assistant-ui-elements-message-queue-list", "The queued list"
      part "assistant-ui-elements-message-queue-item", "One queued message"
      part "assistant-ui-elements-message-queue-cancel", "A remove button"

      def items
        Array(queued).map { |message| message.to_h.symbolize_keys }
      end

      private

      def paper = SURFACES::PAPER
      def field = SURFACES::FIELD
      def mono = SURFACES::MONO
      def ghost = SURFACES::GHOST_BUTTON
    end
  end
end
