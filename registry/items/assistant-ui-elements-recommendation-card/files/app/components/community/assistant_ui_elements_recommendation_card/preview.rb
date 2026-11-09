# frozen_string_literal: true

module Community
  module AssistantUiElementsRecommendationCard
    class Preview < Poetry::Core::Preview::Base
      def idle
        render_component(question: "Which plan fits a five person team?", confidence_label: "high confidence", accepted_label: "Switched to Team",
                         accept_url: "/recommendations/r1/accept", alternatives_url: "/recommendations/r1/alternatives") { "Team plan." }
      end

      def accepted
        render_component(question: "Which plan fits a five person team?", confidence_label: "high confidence", accepted_label: "Switched to Team",
                         state: "accepted") { "Team plan." }
      end
    end
  end
end
