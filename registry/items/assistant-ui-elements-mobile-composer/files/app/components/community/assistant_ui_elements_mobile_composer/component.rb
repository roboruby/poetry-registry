# frozen_string_literal: true

module Community
  module AssistantUiElementsMobileComposer
    # A phone's bottom-edge composer: a row of action chips over an attach
    # button, the message field with its mic, and one round button that is
    # Send, or Stop while running, with the home-indicator bar under it;
    # while the keyboard is open the chips and the bar give way to a
    # "return to send" hint. One form_with to send_url: wraps the input
    # row (field name "message"); Stop submits the same form to stop_url:
    # through formaction; the chips are submit buttons (name "action") in
    # their own form to action_url:. The server renders every state from
    # value:, keyboard_open: and running:; the Stimulus controller keeps
    # the mic and Send in step with the field, submits on Enter, opens the
    # keyboard layout on focus, and dispatches
    # community--assistant-ui-elements-mobile-composer:focus and :attach.
    #
    # Adapted from @assistant-ui/elements-mobile-composer (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_mobile_composer(actions: ["Summarise this", "Translate"],
    #         action_url: chat_actions_path, send_url: chat_messages_path, stop_url: chat_stop_path) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_mobile_composer

      IDENTIFIER = :"community--assistant-ui-elements-mobile-composer"

      AGENT_RULES = [
        "value: is the field's text, keyboard_open: the host's keyboard state, running: a reply is streaming.",
        "actions: are plain strings, posted as \"action\" to action_url:; disabled chips without it.",
        "send_url: takes the \"message\" field; stop_url: is Stop while running; no round button without either.",
        "attachable: true enables the plus button, which only dispatches :attach for the host's own picker."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER do
            register
          end
        end
      end

      option :value, :string, default: "", doc: "The field's text."
      option :keyboard_open, :boolean, default: false, doc: "The keyboard is up: the hint replaces the chips and the home bar."
      option :running, :boolean, default: false, doc: "A reply is running: the round button is Stop."
      option :actions, ActiveModel::Type::Value.new, default: [], doc: "Action chips, as strings."
      option :action_url, :string, doc: "Where a chip posts its action (param action); chips are disabled without it."
      option :send_url, :string, doc: "Where the form posts the message (param message)."
      option :stop_url, :string, doc: "Where Stop posts while running."
      option :attachable, :boolean, default: false, doc: "Enables the plus button, which dispatches :attach."

      part "assistant-ui-elements-mobile-composer", "The composer | states: data-keyboard-open, data-running"
      part "assistant-ui-elements-mobile-composer-actions", "The chip row (closed keyboard only)"
      part "assistant-ui-elements-mobile-composer-action", "An action chip"
      part "assistant-ui-elements-mobile-composer-attach", "The plus button"
      part "assistant-ui-elements-mobile-composer-field", "The field's surface"
      part "assistant-ui-elements-mobile-composer-input", "The message input"
      part "assistant-ui-elements-mobile-composer-mic", "The mic, shown while the field is empty"
      part "assistant-ui-elements-mobile-composer-send", "Send or Stop | states: data-mode=send|stop"
      part "assistant-ui-elements-mobile-composer-home-bar", "The home indicator (closed keyboard only)"
      part "assistant-ui-elements-mobile-composer-hint", "\"return to send\" (open keyboard only)"

      def root_attributes
        super("data-keyboard-open" => keyboard_open.to_s, "data-running" => running.to_s)
      end

      private

      def text = value.to_s
      def action_list = Array(actions).map(&:to_s)
      def instance = @instance ||= poetry_instance_id("assistant-ui-elements-mobile-composer")
      def input_id = "#{instance}-message"

      # The original's (onSend || onStop) &&.
      def round_button? = send_url.present? || stop_url.present?

      def form_url = send_url.presence || stop_url

      def icon(name, klass, **extra)
        render(Poetry::Ui::Icon::Component.new(name: name, class: klass, "aria-hidden": "true", **extra))
      end

      def action_attributes(action)
        attrs = { "type" => action_url.present? ? "submit" : "button", "name" => "action", "value" => action }
        attrs["disabled"] = true if action_url.blank?
        element_attributes(:action, attrs)
      end

      def attach_attributes
        attrs = { "type" => "button", "aria-label" => "Add an attachment" }
        attrs["disabled"] = true unless attachable
        element_attributes(:attach, attrs)
      end

      def input_attributes
        { id: input_id, class: css(:input), placeholder: "Message", autocomplete: "off",
          aria: { label: "Message" }, data: { slot: "assistant-ui-elements-mobile-composer-input" } }
      end

      # disabled={running ? !onStop : !onSend || value === ""}
      def send_attributes
        if running
          attrs = { "type" => "submit", "aria-label" => "Stop", "data-mode" => "stop" }
          if stop_url.present?
            attrs.merge!("formaction" => stop_url, "formmethod" => "post", "formnovalidate" => true)
          else
            attrs["disabled"] = true
          end
        else
          attrs = { "type" => "submit", "aria-label" => "Send", "data-mode" => "send", "data-can-send" => send_url.present?.to_s }
          attrs["disabled"] = true if send_url.blank? || text.empty?
        end
        element_attributes(:send, attrs)
      end
    end
  end
end
