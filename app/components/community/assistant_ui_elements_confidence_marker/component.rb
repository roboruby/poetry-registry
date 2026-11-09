# frozen_string_literal: true

module Community
  module AssistantUiElementsConfidenceMarker
    # A paragraph whose claims are underlined by how well they are backed: a
    # solid green line for what came from a source, amber for what was
    # inferred, a dotted red one for a guess. Hovering or focusing a claim
    # shows its basis in a pill below. The server renders the hovered claim's
    # state; a small Stimulus controller moves it in the browser.
    #
    # Adapted from assistant-ui's elements-confidence-marker (MIT, Copyright
    # (c) 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example
    #   <%= assistant_ui_elements_confidence_marker(claims: [
    #     { id: "a", text: "Rails 8 ships Solid Queue.", confidence: "grounded", basis: "Rails 8 release notes" }
    #   ]) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_confidence_marker

      CONTROLLER = :"community--assistant-ui-elements-confidence-marker"
      SURFACES = Community::AssistantUiElementsSurfacesHelper
      LEVELS = %w[grounded inferred uncertain].freeze
      LABELS = { "grounded" => "from a source", "inferred" => "inferred", "uncertain" => "unverified" }.freeze
      UNDERLINE = {
        "grounded" => "decoration-success/50",
        "inferred" => "decoration-warning/60",
        "uncertain" => "decoration-destructive/50 decoration-dotted"
      }.freeze

      AGENT_RULES = [
        "claims: is a list of hashes {id:, text:, confidence:, basis:}; confidence is grounded, inferred or uncertain.",
        "hovered_id: names the claim whose basis pill shows; an id that matches nothing shows no pill."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :basis_id, from: :basis_id
            value :pill_class, from: :pill_class
            value :dot_class, from: :dot_class
          end
        end
      end

      option :claims, ActiveModel::Type::Value.new, required: true, doc: "The claims, each {id:, text:, confidence:, basis:}."
      option :hovered_id, :string, default: "", doc: "The id of the claim whose basis shows."

      part "assistant-ui-elements-confidence-marker", "The root"
      part "assistant-ui-elements-confidence-marker-claim", "One claim button",
           states: { "data-confidence" => { condition: "the claim's level", values: LEVELS },
                     "data-hovered" => { condition: "the claim is hovered or focused", values: %w[true] } }
      part "assistant-ui-elements-confidence-marker-basis", "The basis pill, role status",
           states: { "data-confidence" => { condition: "the hovered claim's level", values: LEVELS } }
      part "assistant-ui-elements-confidence-marker-dot", "The level dot in the pill"

      def basis_id = @basis_id ||= poetry_instance_id("assistant-ui-elements-confidence-marker")

      def pill_class = class_names(SURFACES::FLOATING, SURFACES::MONO, css(:pill))

      def dot_class = css(:dot)

      private

      def items = @items ||= Array(claims).map { |claim| claim.to_h.symbolize_keys.merge(confidence: level(claim)) }

      def level(claim)
        value = claim.to_h.symbolize_keys[:confidence].to_s
        LEVELS.include?(value) ? value : "inferred"
      end

      def hovered = @hovered ||= items.find { |claim| claim[:id].to_s == hovered_id.to_s }

      def label_for(level) = LABELS.fetch(level)

      def claim_class(claim)
        class_names(css(:claim), UNDERLINE.fetch(claim[:confidence]),
                    "text-foreground/70 data-[hovered=true]:text-foreground/95")
      end

      def claim_button(claim)
        on = claim.equal?(hovered)
        element_tag(:button, "#{claim[:text]} ", type: "button", class: claim_class(claim),
                    "aria-describedby": (basis_id if on),
                    data: { slot: "assistant-ui-elements-confidence-marker-claim", confidence: claim[:confidence],
                            hovered: (on ? "true" : nil), claim_id: claim[:id], label: label_for(claim[:confidence]),
                            basis: claim[:basis] })
      end

      def claim_buttons = safe_join(items.map { |claim| claim_button(claim) })
    end
  end
end
