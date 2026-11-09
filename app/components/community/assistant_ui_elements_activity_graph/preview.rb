# frozen_string_literal: true

module Community
  module AssistantUiElementsActivityGraph
    class Preview < Poetry::Core::Preview::Base
      def default
        last = Date.new(2026, 11, 8)
        days = (0...182).map do |offset|
          day = last - offset
          { date: day.iso8601, count: day.saturday? || day.sunday? ? (offset % 3) : (offset * 7) % 11 }
        end
        render_component(data: days, start: last - 181, end_date: last, title: "Runs", total: "1,026 runs")
      end

      def empty
        render_component(data: [], start: "2026-05-11", end_date: "2026-11-08", title: "Runs", total: "0 runs")
      end
    end
  end
end
