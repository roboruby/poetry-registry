# frozen_string_literal: true

module Community
  module ToolUiDataTable
    class Preview < Poetry::Core::Preview::Base
      COLUMNS = [
        { key: "symbol", label: "Symbol" },
        { key: "price", label: "Price", format: { kind: "currency", currency: "USD" } },
        { key: "change", label: "Change", format: { kind: "delta" } }
      ].freeze
      DATA = [
        { symbol: "AAPL", price: 229.87, change: 3.12 },
        { symbol: "MSFT", price: 431.55, change: -2.48 }
      ].freeze

      def default
        render_component(columns: COLUMNS, data: DATA, row_id_key: "symbol", layout: :table)
      end
    end
  end
end
