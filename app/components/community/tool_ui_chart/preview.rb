# frozen_string_literal: true

module Community
  module ToolUiChart
    class Preview < Poetry::Core::Preview::Base
      DATA = [
        { month: "Jan", revenue: 4200, expenses: 3100 },
        { month: "Feb", revenue: 5100, expenses: 3400 },
        { month: "Mar", revenue: 4800, expenses: 3600 },
        { month: "Apr", revenue: 6200, expenses: 3900 }
      ].freeze
      SERIES = [ { key: "revenue", label: "Revenue" }, { key: "expenses", label: "Expenses" } ].freeze

      def default
        render_component(type: :bar, id: "chart-preview", title: "Revenue and expenses", description: "Q1 to April",
          data: DATA, x_key: "month", series: SERIES, show_legend: true)
      end

      def line
        render_component(type: :line, id: "chart-preview-line", title: "Revenue", data: DATA, x_key: "month",
          series: SERIES.first(1))
      end
    end
  end
end
