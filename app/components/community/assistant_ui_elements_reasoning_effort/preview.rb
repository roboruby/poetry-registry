# frozen_string_literal: true

module Community
  module AssistantUiElementsReasoningEffort
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          levels: [ { key: "low", label: "Low", budget: 2000 }, { key: "medium", label: "Medium", budget: 8000 }, { key: "high", label: "High", budget: 32000 } ],
          selected_key: "medium",
          spent: 5120,
          select_url: "/reasoning/effort"
        )
      end
    end
  end
end
