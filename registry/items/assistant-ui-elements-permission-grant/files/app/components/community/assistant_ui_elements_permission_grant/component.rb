# frozen_string_literal: true

module Community
  module AssistantUiElementsPermissionGrant
    # A card an agent shows when it asks for a capability: an icon tile, the
    # capability and who requested it, a list of what the grant reaches, then
    # Deny, This session and Always while scope: is "pending", or a receipt
    # chip ("denied", "granted · session") once the host has decided.
    #
    # The three buttons live in one form posting to grant_url: with the chosen
    # scope ("denied", "session" or "always"). The server answers with a Turbo
    # Stream replacing the card by its id:; a small controller then moves
    # focus from the vanished button to the receipt.
    #
    # Adapted from @assistant-ui/elements-permission-grant (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui;
    # its receipt focus from @assistant-ui/elements-receipt-focus, ported
    # inline as this item's controller.
    #
    # @example A pending request
    #   <%= assistant_ui_elements_permission_grant(id: "grant_1", capability: "Read your calendar",
    #         requester: "Scheduling agent", reach: ["Event titles"], scope: "pending", grant_url: grants_path) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_permission_grant

      SCOPES = %w[pending session always denied].freeze

      AGENT_RULES = [
        "scope: is pending, session, always or denied; the server sets it.",
        "grant_url: draws one form whose buttons post scope=denied|session|always; without it a pending card shows a pending chip."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-elements-permission-grant" do
            register
            action :morphed, on: "turbo:morph-element"
          end
        end
      end

      option :capability, :string, required: true, doc: "What is being asked for."
      option :requester, :string, required: true, doc: "Who is asking."
      option :reach, ActiveModel::Type::Value.new, default: [], doc: "Strings: what the grant reaches."
      option :scope, :string, default: "pending", doc: "pending, session, always or denied."
      option :grant_url, :string, doc: "Where the buttons post scope; without it a pending card shows a chip."

      validates :scope, inclusion: { in: SCOPES }

      part "assistant-ui-elements-permission-grant", "The card", states: { "data-scope" => { condition: "the scope", values: SCOPES } }
      part "assistant-ui-elements-permission-grant-icon", "The icon tile"
      part "assistant-ui-elements-permission-grant-capability", "The capability name"
      part "assistant-ui-elements-permission-grant-requester", "The requester line"
      part "assistant-ui-elements-permission-grant-reach", "The list of what the grant reaches"
      part "assistant-ui-elements-permission-grant-reach-item", "One reach line"
      part "assistant-ui-elements-permission-grant-actions", "The button row, or the chip once decided"
      part "assistant-ui-elements-permission-grant-deny", "The Deny button"
      part "assistant-ui-elements-permission-grant-session", "The This session button"
      part "assistant-ui-elements-permission-grant-always", "The Always button"
      part "assistant-ui-elements-permission-grant-pending", "The pending chip (no grant_url)"
      part "assistant-ui-elements-permission-grant-receipt", "The receipt chip (focusable)"

      def root_attributes
        super("data-scope" => scope)
      end

      private

      def pending? = scope == "pending"

      def reach_items = Array(reach).map(&:to_s)

      def receipt_text = scope == "denied" ? "denied" : "granted · #{scope}"
    end
  end
end
