# frozen_string_literal: true

module Community
  module CultUiAnalyticsChart
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component
      end

      def signups
        weeks = [ 340, 520, 480, 710, 890, 1250 ]
        render_component(data: weeks.each_with_index.map { |value, index| { date: Date.new(2024, 1, 7) + (index * 7), label: "organic", value: } },
                         value_label: "signups")
      end

      def theme_colors
        render_component(gradient_stops: [ { offset: "0%", color: "var(--chart-1)" }, { offset: "100%", color: "var(--chart-4)" } ],
                         dot_colors: Array.new(7, "var(--chart-2)"), pinned_indices: [ 0 ], grid_lines: 3, height: 220)
      end
    end
  end
end
