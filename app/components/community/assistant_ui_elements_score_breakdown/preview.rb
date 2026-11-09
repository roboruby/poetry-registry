# frozen_string_literal: true

module Community
  module AssistantUiElementsScoreBreakdown
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          verdict: "Strong", total: 7.9, out_of: 10, visible_count: 2, id: "score_preview",
          criteria: [
            { label: "Correctness", score: 9.0, weight: 3, note: "Every test case passes." },
            { label: "Readability", score: 7.5, weight: 2 }
          ]
        )
      end
    end
  end
end
