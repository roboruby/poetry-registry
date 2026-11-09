# frozen_string_literal: true

module Community
  module AssistantUiElementsApprovalCard
    # Human in the loop: the card an agent shows before it runs something
    # with side effects. An icon tile, a title and subtitle, an optional
    # description, the command and a list of details, then the decision row:
    # Deny, Always allow and Allow once while state: is "request", or a
    # receipt ("Approved, running", "Finished", "Denied") once the host has
    # moved the request on. variant: :destructive turns the tile and the
    # allow button to the theme's destructive colour.
    #
    # Each decision is a form posting to the URL the host passes (a missing
    # URL drops its button), carrying assistant-ui-tool-fallback's approval
    # fields: approval[approved] "true"/"false", approval[option_id]
    # "allow-once" | "allow-always" | "reject-once", plus approval[id] and
    # approval[tool_call_id] when given, so all three can share one endpoint.
    # The server answers with a Turbo Stream that re-renders the card with
    # the new state:; a small controller then moves focus from the vanished
    # button to the receipt.
    #
    # Adapted from @assistant-ui/elements-approval-card (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui;
    # its receipt focus from @assistant-ui/elements-receipt-focus, ported
    # inline as this item's controller.
    #
    # @example A pending shell command
    #   <%= assistant_ui_elements_approval_card(state: "request", title: "Run command", subtitle: "Shell",
    #         command: "bin/rails db:migrate", approval_id: approval.id, allow_once_url: decide_path(approval),
    #         always_allow_url: decide_path(approval), deny_url: decide_path(approval)) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_approval_card

      STATES = %w[request running done denied].freeze
      RECEIPT_TEXT = { "running" => "Approved, running", "done" => "Finished", "denied" => "Denied" }.freeze
      RECEIPT_ICONS = { "running" => :"loader-circle", "done" => :check, "denied" => :x }.freeze

      AGENT_RULES = [
        "state: is \"request\" (the decision buttons) or \"running\" | \"done\" | \"denied\" (a receipt); the server sets it.",
        "allow_once_url:, always_allow_url:, deny_url: each draw one button posting approval[approved] and " \
        "approval[option_id] (allow-once, allow-always, reject-once), with approval[id] and approval[tool_call_id] when given.",
        "details: is [{label:, value:}]; icon: is a lucide name (default terminal)."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-elements-approval-card" do
            register
            action :morphed, on: "turbo:morph-element"
          end
        end
      end

      option :state, :string, default: "request", doc: "request, running, done or denied."
      option :title, :string, required: true, doc: "What the agent wants to do."
      option :subtitle, :string, doc: "The tool or source under the title."
      option :description, :string, doc: "A sentence of context, read as the group's description."
      option :command, :string, doc: "The command, shown in a mono field."
      option :details, ActiveModel::Type::Value.new, default: [], doc: "Rows of [{label:, value:}]."
      option :icon, :string, default: "terminal", doc: "A lucide icon name for the tile."
      option :approval_id, :string, doc: "Posted as approval[id]."
      option :tool_call_id, :string, doc: "Posted as approval[tool_call_id]."
      option :allow_once_url, :string, doc: "Where Allow once posts; without it the button is dropped."
      option :always_allow_url, :string, doc: "Where Always allow posts; without it the button is dropped."
      option :deny_url, :string, doc: "Where Deny posts; without it the button is dropped."
      option :allow_once_label, :string, default: "Allow once"
      option :always_allow_label, :string, default: "Always allow"
      option :deny_label, :string, default: "Deny"
      option :status_label, :string, doc: "Replaces the receipt's text."
      style :variant, default: :default, variants: %i[default destructive], doc: "destructive for irreversible actions."

      validates :state, inclusion: { in: STATES }

      part "assistant-ui-elements-approval-card", "The card (role group)",
           states: { "data-variant" => { condition: "the variant", values: %w[default destructive] },
                     "data-state" => { condition: "the state", values: STATES } }
      part "assistant-ui-elements-approval-card-actions", "The decision row, or the receipt once decided"
      part "assistant-ui-elements-approval-card-deny", "The Deny button"
      part "assistant-ui-elements-approval-card-always-allow", "The Always allow button"
      part "assistant-ui-elements-approval-card-allow-once", "The Allow once button"
      part "assistant-ui-elements-approval-card-receipt", "The receipt (role status, focusable)"

      def root_attributes
        attrs = { "role" => "group", "data-variant" => variant.to_s, "data-state" => state, "aria-labelledby" => title_id }
        attrs["aria-describedby"] = description_id if description.present?
        super(attrs)
      end

      private

      # One instance id (the host id: when given), suffixed for each label.
      def instance_id = @instance_id ||= poetry_instance_id("assistant-ui-elements-approval-card")

      def title_id = "#{instance_id}-title"

      def description_id = "#{instance_id}-description"

      def request? = state == "request"

      def destructive? = variant.to_s == "destructive"

      def rows = Array(details).map { _1.to_h.with_indifferent_access }

      def receipt_text = status_label.presence || RECEIPT_TEXT.fetch(state)

      def receipt_icon_element = { "running" => :receipt_spinner, "done" => :receipt_check }.fetch(state, :receipt_icon)

      def icon_tag(name, element) = render(Poetry::Ui::Icon::Component.new(name: name.to_sym, class: css(element), "aria-hidden": "true"))

      # [slot suffix, url, label, approved, option id] in the original's order.
      def decisions
        [
          [ "deny", deny_url, deny_label, "false", "reject-once" ],
          [ "always-allow", always_allow_url, always_allow_label, "true", "allow-always" ],
          [ "allow-once", allow_once_url, allow_once_label, "true", "allow-once" ]
        ].select { _1[1].present? }
      end

      def button_class(suffix)
        return css(:ghost_button) unless suffix == "allow-once"

        destructive? ? css(:allow_destructive) : css(:allow_button)
      end

      def decision_fields
        safe_join([
          (hidden_field_tag("approval[id]", approval_id, id: nil) if approval_id.present?),
          (hidden_field_tag("approval[tool_call_id]", tool_call_id, id: nil) if tool_call_id.present?)
        ].compact)
      end
    end
  end
end
