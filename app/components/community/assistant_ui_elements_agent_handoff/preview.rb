# frozen_string_literal: true

module Community
  module AssistantUiElementsAgentHandoff
    class Preview < Poetry::Core::Preview::Base
      def live
        render_component(from: "Planner", to: "Researcher", reason: "The plan needs live sources before it can go on.",
                         carried: [ "The brief", "Open questions" ], settled: false)
      end

      def settled
        render_component(from: "Planner", to: "Researcher", reason: "Research took over.", settled: true)
      end
    end
  end
end
