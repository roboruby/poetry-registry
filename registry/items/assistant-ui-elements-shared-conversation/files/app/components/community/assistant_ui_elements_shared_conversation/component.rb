# frozen_string_literal: true

module Community
  module AssistantUiElementsSharedConversation
    # A read-only shared chat: a header with the title and who shared it, the
    # turns as bubbles, and a footer with a "Continue in your own chat"
    # button. With continue_url: the button is a POST form; without it the
    # button still renders, as a plain button.
    #
    # Adapted from @assistant-ui/elements-shared-conversation (MIT, Copyright
    # (c) 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_shared_conversation(title: "Mutex vs semaphore", shared_by: "Priya", shared_at: "Nov 6", turns: [{ id: "s1", role: "user", text: "Hi" }], continue_url: "/shares/abc/continue") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_shared_conversation

      SURFACES = Community::AssistantUiElementsSurfacesHelper

      AGENT_RULES = [
        "turns: are hashes {id:, role:, text:}, role \"user\" or \"assistant\"; each turn's DOM id is turn_<id>.",
        "continue_url: absent renders the button as type=button with no form; present, it is a POST form."
      ].freeze

      option :title, :string, default: "", doc: "The conversation's title."
      option :shared_by, :string, default: "", doc: "Who shared it."
      option :shared_at, :string, default: "", doc: "When it was shared, as text."
      option :turns, ActiveModel::Type::Value.new, default: [], doc: "Turns {id:, role:, text:}, in order."
      option :continue_url, :string, default: nil, doc: "POST target for continuing in your own chat."
      option :id, :string, default: nil, doc: "DOM id of the root."

      part "assistant-ui-elements-shared-conversation", "The card root"
      part "assistant-ui-elements-shared-conversation-header", "The title row"
      part "assistant-ui-elements-shared-conversation-title", "The title"
      part "assistant-ui-elements-shared-conversation-meta", "The shared by line"
      part "assistant-ui-elements-shared-conversation-turns", "The turns"
      part "assistant-ui-elements-shared-conversation-turn", "One turn"
      part "assistant-ui-elements-shared-conversation-footer", "The footer"
      part "assistant-ui-elements-shared-conversation-continue", "The continue button"

      def items
        Array(turns).map { |turn| turn.to_h.symbolize_keys }
      end

      private

      def paper = SURFACES::PAPER
      def mono = SURFACES::MONO
      def ink = SURFACES::INK_BUTTON
    end
  end
end
