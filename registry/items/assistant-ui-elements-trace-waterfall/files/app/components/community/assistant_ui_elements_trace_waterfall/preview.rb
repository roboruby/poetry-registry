# frozen_string_literal: true

module Community
  module AssistantUiElementsTraceWaterfall
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          spans: [
            { id: "s1", name: "POST /orders", depth: 0, start_ms: 0, duration_ms: 840, status: "completed" },
            { id: "s2", name: "Order.create", depth: 1, start_ms: 46, duration_ms: 212, status: "completed" },
            { id: "s3", name: "Stripe charge", depth: 1, start_ms: 262, duration_ms: 410, status: "failed" }
          ],
          total_ms: 840,
          visible_count: 3,
          id: "trace_preview"
        )
      end
    end
  end
end
