# frozen_string_literal: true

module Community
  module ReuiDateSelector
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Due date", input_hint: "Try: 2025, Q4, 05/10/2025", today: "2026-12-14")
      end

      def day_range
        render_component(value: { period: :day, operator: :between, start_date: "2026-12-10", end_date: "2027-01-06" },
                         name: "due", today: "2026-12-14")
      end

      def quarters
        render_component(value: { period: :quarter, operator: :is, year: 2025, quarter: 1 }, today: "2026-12-14")
      end

      def year_range
        render_component(value: { period: :year, operator: :between, year: 2018,
                                  range_start: { year: 2018, value: 0 }, range_end: { year: 2021, value: 0 } },
                         today: "2026-12-14")
      end
    end
  end
end
