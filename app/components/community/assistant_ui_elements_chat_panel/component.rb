# frozen_string_literal: true

module Community
  module AssistantUiElementsChatPanel
    # A small chat panel: user messages in a field bubble on the right,
    # assistant messages as quiet paragraphs on the left, three bouncing
    # dots while the assistant is typing, and a composer that is the
    # placeholder in a pill with a round send button. The host owns the
    # thread; messages are {id:, role:, parts:, status:} and only text
    # parts ({type: "text", text:}) are drawn. The send button submits a
    # POST form to url: (disabled without it); the original has no text
    # field, and neither does this. A message's entrance fade plays once:
    # the Stimulus controller community--assistant-ui-elements-chat-panel
    # finishes it at once on a message a Turbo Stream brings back.
    #
    # Adapted from @assistant-ui/elements-chat-panel (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example A thread with the assistant typing
    #   <%= assistant_ui_elements_chat_panel(messages: thread.messages, placeholder: "Ask anything", url: send_path, typing: true) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_chat_panel

      CONTROLLER = :"community--assistant-ui-elements-chat-panel"
      DELAYS = %w[-0.32s -0.16s 0s].freeze

      AGENT_RULES = [
        "messages: is [{id:, role: \"user\" | \"assistant\", parts: [{type: \"text\", text:}], status:}]; each root is #message_<id>.",
        "typing: true, or a last assistant message with status \"running\" and no text, shows the dots.",
        "url: is where the send button posts; without it the button is disabled."
      ].freeze

      use_stimulus do
        on :root do
          controller(CONTROLLER) { register }
        end
      end

      option :messages, ActiveModel::Type::Value.new, default: [], doc: "Messages [{id:, role:, parts:, status:}]."
      option :placeholder, :string, required: true, doc: "The composer's placeholder text."
      option :url, :string, doc: "Where the send button posts; without it the button is disabled."
      option :typing, :boolean, default: false, doc: "Show the typing dots."

      part "assistant-ui-elements-chat-panel-messages", "The scrolling message list"
      part "assistant-ui-elements-chat-panel-message", "One message",
           states: { "data-role" => { condition: "the message's role", values: %w[user assistant] } }
      part "assistant-ui-elements-chat-panel-typing", "The typing dots"
      part "assistant-ui-elements-chat-panel-composer", "The composer pill"

      private

      def rows
        Array(messages).map do |m|
          m = m.to_h.with_indifferent_access
          text = Array(m[:parts]).map { _1.to_h.with_indifferent_access }
                                 .select { _1[:type].to_s == "text" }.map { _1[:text].to_s }.join
          { id: m[:id], role: m[:role].to_s, status: m[:status].to_s, text: text }
        end
      end

      def show_typing?
        return true if typing

        last = rows.last
        last.present? && last[:role] == "assistant" && last[:status] == "running" && last[:text].blank?
      end

      # A running assistant message with no text yet is the dots, not an empty paragraph.
      def visible_rows = rows.reject { _1[:role] == "assistant" && _1[:text].blank? && _1[:status] == "running" }
    end
  end
end
