# frozen_string_literal: true

module Community
  module AssistantUiElementsEditMessage
    # Edit a sent message. The shown half is the bubble: the message as the
    # person sent it, a button that opens the editor. The other half is the
    # editor: a textarea, a warning when sending will discard the replies
    # after it, Cancel and Send. Both halves render inside one root and the
    # server hides the one editing: does not name; a small controller swaps
    # them in the browser at once (click the bubble to edit, Cancel or
    # Escape to go back, focus following). Send is a PATCH form posting
    # text to url:; without a url the button is disabled.
    #
    # What happens to the replies after an edited message is the host's
    # business, so the warning's words are too: warning: replaces "sending
    # discards N replies", for a host that keeps them on another branch.
    #
    # Adapted from @assistant-ui/elements-edit-message (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example A message being edited
    #   <%= assistant_ui_elements_edit_message(value: message.text, discarded_replies: 2, editing: true, url: message_path(message)) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_edit_message

      CONTROLLER = :"community--assistant-ui-elements-edit-message"
      S = Community::AssistantUiElementsSurfacesHelper

      AGENT_RULES = [
        "value: is the message text; editing: true shows the editor first, false the bubble. The browser swaps them after load.",
        "url: is where Send PATCHes text; without it Send is disabled.",
        "discarded_replies: > 0 shows the 'sending discards N replies' warning; warning: replaces those words when the host does something else " \
        "with the replies (for one that branches: 'sending starts a new branch; 2 replies stay on the old one')."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            action :morphed, on: "turbo:morph-element"
          end
        end
      end

      option :value, :string, default: "", doc: "The sent message's text."
      option :discarded_replies, :integer, default: 0, doc: "How many replies after it sending would discard."
      option :warning, :string, doc: "The warning's words, in place of \"sending discards N replies\"; shown when discarded_replies is above 0."
      option :editing, :boolean, default: false, doc: "Show the editor first (the browser toggles it after load)."
      option :url, :string, doc: "Where Send PATCHes the text; without it Send is disabled."

      part "assistant-ui-elements-edit-message", "The root",
           states: { "data-editing" => { condition: "which half is shown", values: %w[true false] } }
      part "assistant-ui-elements-edit-message-bubble", "The message as sent, a button that starts editing"
      part "assistant-ui-elements-edit-message-editor", "The editor surface"
      part "assistant-ui-elements-edit-message-input", "The textarea (name text)"
      part "assistant-ui-elements-edit-message-warning", "The discarded-replies warning"
      part "assistant-ui-elements-edit-message-cancel", "The Cancel button"
      part "assistant-ui-elements-edit-message-send", "The Send button"

      def root_attributes
        super("data-editing" => editing.to_s)
      end

      private

      def warning_text
        warning.presence || "sending discards #{discarded_replies} #{discarded_replies == 1 ? 'reply' : 'replies'}"
      end
    end
  end
end
