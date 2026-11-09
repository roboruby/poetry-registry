# frozen_string_literal: true

module Community
  module AssistantUiElementsTimeline
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          events: [
            { id: "e1", when: "past", time: "09:12", title: "Branch pushed", detail: "fix/orders-n-plus-one" },
            { id: "e2", when: "now", time: "09:20", title: "Deploying to production", detail: "Kamal is rolling three hosts" },
            { id: "e3", when: "future", time: "09:30", title: "Smoke tests" }
          ],
          visible_count: 3
        )
      end
    end
  end
end
