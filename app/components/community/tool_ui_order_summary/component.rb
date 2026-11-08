# frozen_string_literal: true

module Community
  module ToolUiOrderSummary
    # An order card: each item with an image (or a package icon), its
    # description and quantity and its line total, then a pricing breakdown
    # with subtotal, discount, shipping, tax and total. Passing choice:
    # turns it into a receipt with a check and the order number and date.
    #
    # Adapted from tool-ui's order-summary (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A summary
    #   <%= tool_ui_order_summary(id: "o1", items: [{ id: "a", name: "Mug", unit_price: 12 }], pricing: { subtotal: 12, total: 12 }) %>
    class Component < Poetry::Core::Component
      helper :tool_ui_order_summary

      AGENT_RULES = [
        "items: is a list of { id:, name:, unit_price: } hashes with optional description:, image_url:, quantity:; pricing: is a hash with subtotal: and total:.",
        "choice: { order_id:, confirmed_at: } renders the receipt; leave it out for the summary."
      ].freeze

      SYMBOLS = { "USD" => "$", "EUR" => "€", "GBP" => "£", "JPY" => "¥", "CAD" => "CA$", "AUD" => "A$", "INR" => "₹" }.freeze

      option :id, :string, required: true, doc: "A stable id for the card."
      option :title, :string, default: "Order Summary", doc: "The heading."
      option :items, ActiveModel::Type::Value.new, default: [], doc: "Items as { id:, name:, unit_price: } hashes, with optional description:, image_url:, quantity:."
      option :pricing, ActiveModel::Type::Value.new, doc: "Pricing as a hash: subtotal:, total:, optional tax:, tax_label:, shipping:, discount:, discount_label:, currency:."
      option :choice, ActiveModel::Type::Value.new, doc: "{ order_id:, confirmed_at: } renders the receipt."

      part "tool-ui-order-summary", "The article holding the card"
      part "tool-ui-order-summary-card", "The bordered card"

      private

      def title_id = "#{id}-title"
      def receipt? = choice.present?
      def price = (pricing || {}).to_h.with_indifferent_access
      def currency = price[:currency].presence || "USD"
      def valid? = rows.any? && pricing.present?

      def rows
        Array(items).map { |item| item.to_h.with_indifferent_access }
      end

      def money(amount)
        amount = amount.to_f
        sign = amount.negative? ? "-" : ""
        digits = helpers.number_with_precision(amount.abs, precision: 2, delimiter: ",")
        symbol = SYMBOLS[currency]
        symbol ? "#{sign}#{symbol}#{digits}" : "#{sign}#{currency} #{digits}"
      end

      def quantity_of(item) = (item[:quantity] || 1).to_i

      def line_total(item) = money(item[:unit_price].to_f * quantity_of(item))

      def detail(item)
        [ item[:description].presence, ("Qty: #{quantity_of(item)}" unless quantity_of(item) == 1) ].compact.join(" · ")
      end

      def receipt_line
        info = choice.to_h.with_indifferent_access
        date = (Time.zone ? Time.zone.parse(info[:confirmed_at].to_s) : Time.parse(info[:confirmed_at].to_s)) if info[:confirmed_at].present?
        [ ("##{info[:order_id]}" if info[:order_id].present?), date&.strftime("%b %-d, %Y") ].compact.join(" · ")
      rescue ArgumentError
        ("##{info[:order_id]}" if info[:order_id].present?).to_s
      end

      def shown?(key) = !price[key].nil?
    end
  end
end
