# frozen_string_literal: true

module Community
  module AssistantUiElementsModelPicker
    # Models grouped by family, one row each with its context size, price and
    # capability chips; the selected row carries a check. With select_url:
    # every row is a button in its own form that posts the model_id, and a
    # small controller moves the selection at once; without it the rows are
    # read-only.
    #
    # Adapted from @assistant-ui/elements-model-picker (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_model_picker(models: [{ id: "sonnet", name: "Claude Sonnet 4.5", family: "Anthropic", context: "200k", price: "$3 / $15", capabilities: ["vision"] }], selected_id: "sonnet", select_url: "/chat/model") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_model_picker

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      CONTROLLER = "community--assistant-ui-elements-model-picker"

      AGENT_RULES = [
        "models: are hashes {id:, name:, family:, context:, price:, capabilities: []}; families appear in first-seen order.",
        "select_url: absent renders read-only rows (aria-current on the selected); present, each row posts a hidden model_id and the host re-renders the picker."
      ].freeze

      option :models, ActiveModel::Type::Value.new, default: [], doc: "Pickable models {id:, name:, family:, context:, price:, capabilities:}."
      option :selected_id, :string, default: nil, doc: "The id of the selected model."
      option :select_url, :string, default: nil, doc: "POST target for choosing a model; absent makes the picker read-only."

      part "assistant-ui-elements-model-picker", "The picker root"
      part "assistant-ui-elements-model-picker-family", "One family group"
      part "assistant-ui-elements-model-picker-family-label", "A family heading"
      part "assistant-ui-elements-model-picker-row", "One model row (data-model-id)"
      part "assistant-ui-elements-model-picker-check", "The selected check"
      part "assistant-ui-elements-model-picker-name", "The model name"
      part "assistant-ui-elements-model-picker-capability", "A capability chip"
      part "assistant-ui-elements-model-picker-context", "The context size"
      part "assistant-ui-elements-model-picker-price", "The price"

      def items = Array(models).map { |model| model.to_h.symbolize_keys }

      def families = items.map { |model| model[:family] }.uniq

      def selected?(model) = model[:id].to_s == selected_id.to_s

      private

      def field = SURFACES::FIELD
      def mono = SURFACES::MONO
    end
  end
end
