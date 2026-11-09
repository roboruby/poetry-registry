# frozen_string_literal: true

module Community
  module AssistantUiElementsMemoryChips
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(forget_url: "/memories", chips: [
          { id: "m1", text: "Prefers metric units", change: "added" },
          { id: "m2", text: "Works in Lisbon", change: "updated" },
          { id: "m3", text: "Vegetarian", change: "existing" }
        ])
      end
    end
  end
end
