# frozen_string_literal: true

module Community
  module AssistantUiElementsTodoList
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          title: "Fix the orders page", revision: 2, max_visible: 2,
          items: [
            { id: "t1", text: "Read the failing spec", status: "done" },
            { id: "t2", text: "Add a request spec", status: "active", description: "spec/requests/orders_spec.rb" },
            { id: "t3", text: "Update the CHANGELOG", status: "pending" },
            { id: "t4", text: "Open the pull request", status: "pending" }
          ]
        )
      end
    end
  end
end
