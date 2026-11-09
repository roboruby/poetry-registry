# frozen_string_literal: true

module Community
  module AssistantUiHeatGraph
    class Preview < Poetry::Core::Preview::Base
      def default
        last = Date.new(2026, 11, 8)
        days = (0...365).map do |offset|
          day = last - offset
          { date: day.iso8601, count: day.saturday? || day.sunday? ? (offset % 3) : (offset * 7) % 11 }
        end
        render_component(data: days, end_date: last)
      end

      def empty
        render_component(data: [], end_date: Date.new(2026, 11, 8))
      end
    end
  end
end
