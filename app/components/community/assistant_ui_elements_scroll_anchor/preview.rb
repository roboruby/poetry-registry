# frozen_string_literal: true

module Community
  module AssistantUiElementsScrollAnchor
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          id: "anchor_preview",
          messages: [
            { role: "user", text: "Why is the orders page slow?" },
            { role: "assistant", text: "The orders query scans the whole table. There is no index on customer_id." },
            { role: "user", text: "Can you add one?" },
            { role: "assistant", text: "Added a migration with an index on orders.customer_id." },
            { role: "user", text: "How much faster is it?" }
          ]
        )
      end

      def paused
        render_component(
          paused: true,
          messages: [
            { role: "user", text: "Why is the orders page slow?" },
            { role: "assistant", text: "The orders query scans the whole table." },
            { role: "user", text: "Can you add an index?" },
            { role: "assistant", text: "Added one on orders.customer_id." }
          ]
        )
      end
    end
  end
end
