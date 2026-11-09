# frozen_string_literal: true

module Community
  module AssistantUiElementsMathBlock
    class Preview < Poetry::Core::Preview::Base
      M = Community::AssistantUiElementsMathBlockHelper

      def default
        render_component(label: "simplify", steps: sample_steps, visible_steps: 3)
      end

      def partial
        render_component(steps: sample_steps, visible_steps: 1)
      end

      private

      def sample_steps
        [
          { expression: [ "x", M.sup("2"), " · x", M.sup("3") ], note: "start" },
          { expression: [ "x", M.sup("2 + 3") ], note: "add the exponents" },
          { expression: [ "x", M.sup("5") ], note: "done" }
        ]
      end
    end
  end
end
