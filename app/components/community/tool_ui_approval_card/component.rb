# frozen_string_literal: true

module Community
  module ToolUiApprovalCard
    # A card that asks a person to approve or deny an action: an icon, a
    # title, a description, key and value details, and Deny and Approve
    # buttons. Once decided it becomes a one-line receipt. Approve and Deny
    # (and Escape) swap the receipt in at once and dispatch an event for
    # the page to act on; choice: renders the receipt from the server.
    #
    # Adapted from tool-ui's approval-card (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A destructive request
    #   <%= tool_ui_approval_card(title: "Delete production database?", icon: "trash", variant: :destructive,
    #                             metadata: [{ key: "Database", value: "prod-main" }]) %>
    class Component < Poetry::Core::Component
      helper :tool_ui_approval_card

      VARIANTS = %i[default destructive].freeze
      CHOICES = %w[approved denied].freeze

      AGENT_RULES = [
        "Approve and Deny only dispatch community--tool-ui-approval-card:confirm and :cancel; the host page performs the action.",
        "icon: is a lucide name such as shield-check; metadata: is a list of { key:, value: } hashes."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--tool-ui-approval-card" do
            register
            action :escape, on: "keydown.esc"
          end
        end
        on :card do
          controller :"community--tool-ui-approval-card" do
            target :card
          end
        end
        on :receipt do
          controller :"community--tool-ui-approval-card" do
            target :receipt
          end
        end
        on :receipt_approved do
          controller :"community--tool-ui-approval-card" do
            target :approved
          end
        end
        on :receipt_denied do
          controller :"community--tool-ui-approval-card" do
            target :denied
          end
        end
        on :receipt_label do
          controller :"community--tool-ui-approval-card" do
            target :label
          end
        end
        on :deny do
          controller :"community--tool-ui-approval-card" do
            action :cancel, on: :click
          end
        end
        on :approve do
          controller :"community--tool-ui-approval-card" do
            action :confirm, on: :click
          end
        end
      end

      option :title, :string, required: true, doc: "What is being asked."
      option :description, :string, doc: "A line of explanation under the title."
      option :icon, :string, doc: "A lucide icon name shown beside the title, such as shield-check."
      option :metadata, ActiveModel::Type::Value.new, default: [], doc: "Details as a list of { key:, value: } hashes."
      option :variant, :symbol, default: :default, doc: "default or destructive."
      option :confirm_label, :string, default: "Approve", doc: "The approve button's text."
      option :cancel_label, :string, default: "Deny", doc: "The deny button's text."
      option :choice, :string, doc: "approved or denied: renders the receipt instead of the question."

      validates :variant, inclusion: { in: VARIANTS }
      validates :choice, inclusion: { in: CHOICES }, allow_blank: true

      part "tool-ui-approval-card", "The root holding the question and its receipt"
      part "tool-ui-approval-card-card", "The question: icon, title, description, details and the buttons"
      part "tool-ui-approval-card-receipt", "The one-line receipt shown once decided"

      private

      def destructive? = variant == :destructive
      def decided? = choice.present?
      def approved? = choice == "approved"

      def receipt_label
        if approved?
          t("community.tool_ui_approval_card.approved", default: "Approved")
        else
          t("community.tool_ui_approval_card.denied", default: "Denied")
        end
      end

      def title_id = "#{instance_id}-title"
      def description_id = "#{instance_id}-description"
      def instance_id = @instance_id ||= poetry_instance_id("tool-ui-approval-card")

      def rows
        Array(metadata).filter_map do |item|
          item = item.to_h.with_indifferent_access
          item if item[:key].present?
        end
      end
    end
  end
end
