# frozen_string_literal: true

module Community
  module AssistantUiElementsMessageActions
    # The row of small ghost buttons under an assistant message: copy,
    # helpful, unhelpful, regenerate and more. Copy writes text: to the
    # clipboard in the browser and swaps its icon for a check for two
    # seconds. Helpful and unhelpful are forms posting reaction ("up",
    # "down", or "" to clear the pressed one) to reaction_url:, regenerate
    # a form posting to regenerate_url:; each shows its new state the
    # moment it is pressed and the host answers with a Turbo Stream that
    # re-renders the row. More dispatches a `more` event with the message
    # id for the host to open its own menu. A form control whose url is
    # absent renders disabled.
    #
    # Adapted from @assistant-ui/elements-message-actions (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    # Composes assistant-ui-elements-surfaces for the ghost button and the
    # icon swap.
    #
    # @example
    #   <%= assistant_ui_elements_message_actions(text: message.text, reaction: message.reaction,
    #         reaction_url: message_reaction_path(message), regenerate_url: message_regenerate_path(message),
    #         message_id: message.id) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_message_actions

      CONTROLLER = :"community--assistant-ui-elements-message-actions"
      REACTIONS = %w[up down].freeze

      AGENT_RULES = [
        "text: is what the copy button writes to the clipboard (browser only; copied: true renders the copied state).",
        "reaction_url: receives POST reaction=\"up\" | \"down\" | \"\" (\"\" clears); regenerate_url: receives POST. " \
        "Both carry message_id when given. Without a url the control renders disabled.",
        "reaction: (\"up\", \"down\" or nil) and regenerating: are the server's state; answer each POST with a Turbo Stream " \
        "replacing the row. More dispatches community--assistant-ui-elements-message-actions:more { message_id }."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :text
            value :message_id
            action :submitted, on: "submit"
            action :morphed, on: "turbo:morph-element"
          end
        end
      end

      option :text, :string, required: true, doc: "The message text the copy button writes to the clipboard."
      option :copied, :boolean, default: false, doc: "Renders the copied state (check icon, success colour)."
      option :reaction, :string, doc: "The current reaction: \"up\", \"down\" or nil."
      option :regenerating, :boolean, default: false, doc: "Spins the regenerate icon."
      option :reaction_url, :string, doc: "Where helpful and unhelpful post reaction; without it both are disabled."
      option :regenerate_url, :string, doc: "Where regenerate posts; without it the button is disabled."
      option :message_id, :string, doc: "Sent as message_id with every form and in the more event's detail."

      validates :reaction, inclusion: { in: REACTIONS }, allow_blank: true

      part "assistant-ui-elements-message-actions", "The row of controls",
           states: { "data-reaction" => { condition: "always", values: [ "up", "down", "" ] },
                     "data-regenerating" => { condition: "always", values: %w[true false] },
                     "data-copied" => { condition: "always", values: %w[true false] } }
      part "assistant-ui-elements-message-actions-copy", "The copy button"
      part "assistant-ui-elements-message-actions-copy-icon", "The copy glyph"
      part "assistant-ui-elements-message-actions-check-icon", "The check glyph shown once copied"
      part "assistant-ui-elements-message-actions-up", "The helpful button (aria-pressed)"
      part "assistant-ui-elements-message-actions-down", "The unhelpful button (aria-pressed)"
      part "assistant-ui-elements-message-actions-regenerate", "The regenerate button"
      part "assistant-ui-elements-message-actions-more", "The more button (dispatches more)"

      def root_attributes
        super("data-reaction" => current_reaction, "data-regenerating" => regenerating.to_s, "data-copied" => copied.to_s)
      end

      private

      def current_reaction = REACTIONS.include?(reaction.to_s) ? reaction.to_s : ""

      def pressed?(kind) = current_reaction == kind

      # What pressing the button sends: the pressed one clears.
      def reaction_value(kind) = pressed?(kind) ? "" : kind

      def target_data(name, **more)
        { "#{CONTROLLER.to_s.tr("-", "_")}_target": name }.merge(more)
      end

      def slot(suffix) = "assistant-ui-elements-message-actions-#{suffix}"

      def icon(name, element, suffix = nil)
        attrs = { name: name, class: css(element), "aria-hidden": "true" }
        attrs[:data] = { slot: slot(suffix) } if suffix
        render(Poetry::Ui::Icon::Component.new(**attrs))
      end

      def message_field
        hidden_field_tag(:message_id, message_id, id: nil) if message_id.present?
      end

      def reaction_button(kind, label, icon_name)
        attrs = { type: (reaction_url.present? ? :submit : :button), class: css(:button),
                  "aria-label": label, "aria-pressed": pressed?(kind).to_s,
                  data: target_data(kind, slot: slot(kind)) }
        if reaction_url.present?
          attrs[:name] = "reaction"
          attrs[:value] = reaction_value(kind)
        else
          attrs[:disabled] = true
        end
        button_tag(**attrs) { icon(icon_name, :icon) }
      end
    end
  end
end
