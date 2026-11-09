# frozen_string_literal: true

module Community
  module AssistantUiElementsAgentPlan
    class Preview < Poetry::Core::Preview::Base
      STEPS = [
        "Read the repository",
        { id: "tests", label: "Write failing tests", description: "Covering the parser edge cases" },
        "Fix the parser",
        "Run the suite",
        "Open a pull request"
      ].freeze

      def midway
        render_component(steps: STEPS, active_index: 1)
      end

      def finished
        render_component(steps: STEPS, active_index: STEPS.length)
      end
    end
  end
end
