# frozen_string_literal: true

module Community
  module ToolUiOrderSummary
    class Preview < Poetry::Core::Preview::Base
      ITEMS = [
        { id: "mug", name: "Ceramic mug", description: "Matte white", quantity: 2, unit_price: 14.5 },
        { id: "tote", name: "Canvas tote", unit_price: 22 }
      ].freeze
      PRICING = { subtotal: 51, shipping: 0, tax: 4.08, total: 55.08 }.freeze

      def default
        render_component(id: "preview-order", items: ITEMS, pricing: PRICING)
      end

      def receipt
        render_component(id: "preview-receipt", items: ITEMS, pricing: PRICING,
          choice: { order_id: "10482", confirmed_at: "2026-11-08T10:00:00Z" })
      end
    end
  end
end
