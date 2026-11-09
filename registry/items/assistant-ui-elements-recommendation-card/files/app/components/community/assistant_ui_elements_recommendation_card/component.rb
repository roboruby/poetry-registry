# frozen_string_literal: true

module Community
  module AssistantUiElementsRecommendationCard
    # A card holding a question and the recommended answer, with a confidence
    # meter (three bars and a label), Alternatives and Accept buttons while
    # state: is "idle", or a receipt chip once "accepted". The block is the
    # recommendation's text.
    #
    # Each button posts its own form to accept_url: / alternatives_url:; without
    # a url it is a plain button, as the original renders it without its
    # callback. The server answers with a Turbo Stream replacing the card by its
    # id:; a small controller then moves focus from the vanished buttons to the
    # receipt.
    #
    # Adapted from @assistant-ui/elements-recommendation-card (MIT, Copyright
    # (c) 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui;
    # its receipt focus from @assistant-ui/elements-receipt-focus, ported
    # inline as this item's controller.
    #
    # @example An idle card
    #   <%= assistant_ui_elements_recommendation_card(id: "recommendation_r1", question: "Which plan?",
    #         confidence_label: "high confidence", accepted_label: "Switched", accept_url: "/r/1/accept") { "Team plan." } %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_recommendation_card

      STATES = %w[idle accepted].freeze

      AGENT_RULES = [
        "state: is idle or accepted; the server sets it and replaces the card by its id: when it changes.",
        "accept_url: and alternatives_url: each draw a POST form; without one the button is inert."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-elements-recommendation-card" do
            register
            action :morphed, on: "turbo:morph-element"
          end
        end
      end

      option :question, :string, required: true, doc: "The question."
      option :confidence_label, :string, required: true, doc: "Text beside the confidence bars."
      option :accepted_label, :string, required: true, doc: "Receipt text once accepted."
      option :state, :string, default: "idle", doc: "idle or accepted."
      option :accept_url, :string, doc: "Where Accept posts."
      option :alternatives_url, :string, doc: "Where Alternatives posts."

      validates :state, inclusion: { in: STATES }

      part "assistant-ui-elements-recommendation-card", "The card", states: { "data-state" => { condition: "the state", values: STATES } }
      part "assistant-ui-elements-recommendation-card-question", "The question"
      part "assistant-ui-elements-recommendation-card-body", "The recommendation text"
      part "assistant-ui-elements-recommendation-card-footer", "The footer row"
      part "assistant-ui-elements-recommendation-card-confidence", "The confidence meter and label"
      part "assistant-ui-elements-recommendation-card-bars", "The three bars"
      part "assistant-ui-elements-recommendation-card-bar", "One bar"
      part "assistant-ui-elements-recommendation-card-confidence-label", "The confidence label"
      part "assistant-ui-elements-recommendation-card-actions", "The button group"
      part "assistant-ui-elements-recommendation-card-alternatives", "The Alternatives button"
      part "assistant-ui-elements-recommendation-card-accept", "The Accept button"
      part "assistant-ui-elements-recommendation-card-receipt", "The receipt chip (focusable)"

      def root_attributes
        super("data-state" => state)
      end

      private

      def idle? = state == "idle"
    end
  end
end
