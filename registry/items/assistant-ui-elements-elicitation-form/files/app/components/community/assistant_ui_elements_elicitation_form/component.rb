# frozen_string_literal: true

module Community
  module AssistantUiElementsElicitationForm
    # An MCP elicitation: a server asks the person for a few values before it
    # goes on. A plug tile, the server's name and "needs input", the
    # server's message, then the fields (text, a choice of pills, a toggle)
    # and Decline / Send. With url: and state "request" the fields are live:
    # one form posting fields[<name>] to url:, Send disabled while a
    # required field is blank. Without url: the values read back as spans.
    # Once the host moves the request on (state "accepted" or "declined")
    # the buttons give way to a receipt, and focus that sat on a button
    # moves to the receipt.
    #
    # Adapted from @assistant-ui/elements-elicitation-form (MIT, Copyright
    # (c) 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui;
    # its receipt focus from @assistant-ui/elements-receipt-focus, ported
    # inline as this item's controller.
    #
    # @example
    #   <%= assistant_ui_elements_elicitation_form(id: dom_id(elicitation), server: "deploy-tools",
    #         message: elicitation.message, fields: elicitation.fields, state: elicitation.state,
    #         url: elicitation_path(elicitation), decline_url: decline_elicitation_path(elicitation)) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_elicitation_form

      SLOT = "assistant-ui-elements-elicitation-form"
      STATES = %w[request accepted declined].freeze
      KINDS = %w[text choice toggle].freeze

      AGENT_RULES = [
        "fields: are [{name:, label:, value:, kind: \"text\" | \"choice\" | \"toggle\", options: [...], required:}]; a toggle's value is \"true\" or \"false\".",
        "state: is \"request\", \"accepted\" or \"declined\"; the server sets it and re-renders the form (give it an id:).",
        "url: makes a request live: one form posting fields[<name>]; decline_url: is where Decline posts (absent, Decline is disabled)."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-elements-elicitation-form" do
            register
            action :pressed, on: "click"
            action :typed, on: "input"
            action :morphed, on: "turbo:morph-element"
          end
        end
      end

      option :server, :string, required: true, doc: "The MCP server asking."
      option :message, :string, required: true, doc: "What the server says it needs."
      option :fields, ActiveModel::Type::Value.new, default: [], doc: "[{name:, label:, value:, kind:, options:, required:}]."
      option :state, :string, default: "request", doc: "request, accepted or declined."
      option :url, :string, doc: "Where Send posts fields[<name>]; without it the fields are read-only."
      option :decline_url, :string, doc: "Where Decline posts; without it Decline is disabled."

      validates :state, inclusion: { in: STATES }

      part SLOT, "The form card", states: { "data-state" => { condition: "the state", values: STATES } }
      part "#{SLOT}-icon", "The plug tile"
      part "#{SLOT}-server", "The server's name"
      part "#{SLOT}-status", "\"needs input\""
      part "#{SLOT}-message", "The server's message"
      part "#{SLOT}-field", "One field", states: { "data-kind" => { condition: "the field's kind", values: KINDS } }
      part "#{SLOT}-label", "A field's label"
      part "#{SLOT}-input", "A text field's input, or its read-only value"
      part "#{SLOT}-choice", "One pill of a choice", states: { "data-chosen" => { condition: "the chosen option", values: %w[true false] } }
      part "#{SLOT}-toggle", "A toggle (role switch while live)", states: { "data-checked" => { condition: "on", values: %w[true false] } }
      part "#{SLOT}-decline", "The Decline button"
      part "#{SLOT}-send", "The Send button"
      part "#{SLOT}-receipt", "The receipt once answered (focusable)"

      def root_attributes
        super("data-state" => state)
      end

      private

      def instance_id = @instance_id ||= poetry_instance_id(SLOT)

      def form_id = "#{instance_id}-form"

      def decline_form_id = "#{instance_id}-decline"

      def request? = state == "request"

      def interactive? = request? && url.present?

      def rows = Array(fields).map { _1.to_h.symbolize_keys }

      def label_id(index) = "#{instance_id}-#{index}"

      def input_id(index) = "#{label_id(index)}-input"

      def param(row) = "fields[#{row[:name]}]"

      def value(row) = row[:value].to_s

      def on?(row) = value(row) == "true"

      def required?(row) = row[:required] == true

      # The original's missingRequired: a required, non-toggle field left blank.
      def missing_required?
        interactive? && rows.any? { _1[:kind] != "toggle" && required?(_1) && value(_1).strip.empty? }
      end

      def icon_tag(name, element) = render(Poetry::Ui::Icon::Component.new(name: name, class: css(element), "aria-hidden": "true"))

      def label_content(row)
        safe_join([ row[:label], (content_tag(:span, " *", class: css(:required)) if required?(row)) ].compact)
      end

      def field_attributes(row)
        { class: css(:field), "data-slot": "#{SLOT}-field", "data-kind": row[:kind].to_s, "data-required": required?(row).to_s }
      end

      def pill_attributes(row, option)
        chosen = option.to_s == value(row)
        attrs = { class: css(interactive? ? :pill_button : :pill), "data-slot": "#{SLOT}-choice", "data-chosen": chosen.to_s }
        interactive? ? attrs.merge(type: "button", "aria-pressed": chosen.to_s, "data-value": option.to_s) : attrs
      end
    end
  end
end
