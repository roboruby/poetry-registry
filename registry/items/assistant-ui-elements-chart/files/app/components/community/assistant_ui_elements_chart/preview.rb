# frozen_string_literal: true

module Community
  module AssistantUiElementsChart
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Revenue", value: "$48.2k", delta: "+12.4%", points: [ 12, 14, 13, 18, 21, 19, 24 ], visible_count: 7)
      end

      def latency
        render_component(label: "p95 latency", value: "412 ms", delta: "+38 ms", points: [ 310, 320, 305, 360, 390, 412 ],
                         visible_count: 6, variant: "line", up_is_good: false)
      end

      def bars
        render_component(label: "Signups", value: "1,204", delta: "0%", points: [ 40, 52, 47, 61, 55, 58, 58 ],
                         visible_count: 7, variant: "bars")
      end
    end
  end
end
