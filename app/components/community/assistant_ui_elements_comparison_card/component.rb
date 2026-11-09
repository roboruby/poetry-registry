# frozen_string_literal: true

module Community
  module AssistantUiElementsComparisonCard
    # Options weighed side by side: each shows its name, a headline and one row
    # per trait label (a check and the trait, or a minus and the label when the
    # option lacks it), the recommended one marked "pick", then the reason.
    #
    # Adapted from assistant-ui's elements-comparison-card (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example Two options
    #   <%= assistant_ui_elements_comparison_card(trait_labels: ["Setup"], recommended_id: "pg", reason: "Simpler.",
    #         options: [{ id: "pg", name: "Postgres", headline: "Server", traits: ["Managed"] }]) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_comparison_card

      option :trait_labels, ActiveModel::Type::Value.new, default: [], doc: "List of trait names, one row each."
      option :options, ActiveModel::Type::Value.new, default: [], doc: "List of { id:, name:, headline:, traits: [String or false] }."
      option :recommended_id, :string, doc: "The id of the recommended option."
      option :reason, :string, doc: "A sentence arguing the pick."

      part "assistant-ui-elements-comparison-card-option", "One option column",
           states: { "data-recommended" => { condition: "false", values: %w[true] } }
      part "assistant-ui-elements-comparison-card-pick", "The pick marker"
      part "assistant-ui-elements-comparison-card-trait", "One trait row",
           states: { "data-absent" => { condition: "false", values: %w[true] } }
      part "assistant-ui-elements-comparison-card-reason", "The reason paragraph"

      # @api private
      def option_list
        Array(options).map do |o|
          h = o.to_h.symbolize_keys
          { id: h[:id].to_s, name: h[:name].to_s, headline: h[:headline].to_s, traits: Array(h[:traits]) }
        end
      end
    end
  end
end
