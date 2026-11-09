# frozen_string_literal: true

module Community
  module AssistantUiElementsFeedbackDialog
    # The card shown after a thumbs-down: "What went wrong?", reason pills, an
    # optional note and Send feedback, then a thank-you line once sent. With
    # url: it is a POST form (reasons[] checkboxes drawn as pills, a note
    # textarea); the pills toggle at once through native checkbox semantics,
    # standing in for the original's aria-pressed buttons. Without url: it is
    # read only. The status region is always mounted so a screen reader
    # announces the change; the controller fills it on submit and the server's
    # sent: true render carries the same text.
    #
    # Adapted from @assistant-ui/elements-feedback-dialog (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example An open card
    #   <%= assistant_ui_elements_feedback_dialog(reasons: ["Too long", "Outdated"], url: message_feedback_path(message)) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_feedback_dialog

      THANKS = "Thanks. That helps us tune the model."

      AGENT_RULES = [
        "reasons: is a list of strings; selected: the ones checked; note: the textarea's text.",
        "url: makes it a POST form (reasons[], note); without it the card is read only.",
        "sent: true renders the thank-you line alone; re-render with it from the form's Turbo Stream."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-elements-feedback-dialog" do
            register
            action :submitted, on: "submit"
            action :morphed, on: "turbo:morph-element"
          end
        end
      end

      option :reasons, ActiveModel::Type::Value.new, default: [], doc: "The reason labels."
      option :selected, ActiveModel::Type::Value.new, default: [], doc: "The reasons already chosen."
      option :note, :string, default: "", doc: "The note field's text."
      option :sent, :boolean, default: false, doc: "True once the feedback is sent."
      option :url, :string, doc: "Where the form posts; without it the card is read only."

      part "assistant-ui-elements-feedback-dialog", "The card", states: { "data-sent" => { condition: "sent", values: %w[true false] } }
      part "assistant-ui-elements-feedback-dialog-status", "The always-mounted live region (role status)"
      part "assistant-ui-elements-feedback-dialog-heading", "The \"What went wrong?\" title"
      part "assistant-ui-elements-feedback-dialog-reasons", "The row of reason pills"
      part "assistant-ui-elements-feedback-dialog-reason", "One reason pill"
      part "assistant-ui-elements-feedback-dialog-note", "The note textarea"
      part "assistant-ui-elements-feedback-dialog-submit", "The Send feedback button"

      def root_attributes
        super("data-sent" => sent.to_s)
      end

      private

      def reason_list = Array(reasons).map(&:to_s)

      def chosen?(reason) = Array(selected).map(&:to_s).include?(reason)

      def editable? = url.present?

      def icon_tag(name, element) = render(Poetry::Ui::Icon::Component.new(name: name.to_sym, class: css(element), "aria-hidden": "true"))

      def thanks_markup = safe_join([ icon_tag(:check, :thanks_icon), THANKS ], " ")
    end
  end
end
