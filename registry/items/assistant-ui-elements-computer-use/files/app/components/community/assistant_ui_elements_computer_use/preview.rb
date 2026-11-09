# frozen_string_literal: true

module Community
  module AssistantUiElementsComputerUse
    class Preview < Poetry::Core::Preview::Base
      STEPS = [
        { id: "s1", action: "click", target: "Email", x: 30, y: 30 },
        { id: "s2", action: "type", target: "ada@example.com", x: 40, y: 32 },
        { id: "s3", action: "click", target: "Password", x: 35, y: 55 }
      ].freeze

      def default
        render_component(url: "app.example.com/signup", steps: STEPS, active_index: 2) { "" }
      end
    end
  end
end
