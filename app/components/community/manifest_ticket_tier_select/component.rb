# frozen_string_literal: true

module Community
  module ManifestTicketTierSelect
    # A ticket tier picker: one card per tier with round minus and plus
    # buttons for the quantity (capped by max_per_order and available), the
    # price with its fee, the sales end date and a description, beside an
    # order summary with line items, subtotal, fees and total, and a Check
    # out button. The quantities and the summary update in the browser at
    # once; Check out dispatches community--manifest-ticket-tier-select:checkout
    # with { selections, total }.
    #
    # Adapted from manifest's ticket-tier-select (MIT, Copyright (c) 2026
    # MNFST, Inc), https://github.com/mnfst/manifest-ui.
    #
    # @example Two tiers
    #   <%= manifest_ticket_tier_select(
    #         event: { title: "Concert Night", date: "Friday, Feb 6 · 8pm", currency: "USD" },
    #         tiers: [ { name: "General Admission", price: 45, fee: 5, available: 100 },
    #                  { name: "VIP", price: 150, fee: 15, available: 20, max_per_order: 4 } ]) %>
    class Component < Poetry::Core::Component
      helper :manifest_ticket_tier_select

      SYMBOLS = {
        "USD" => "$", "EUR" => "€", "GBP" => "£", "JPY" => "¥", "CNY" => "CN¥", "INR" => "₹",
        "KRW" => "₩", "CAD" => "CA$", "AUD" => "A$", "NZD" => "NZ$", "MXN" => "MX$", "BRL" => "R$"
      }.freeze

      AGENT_RULES = [
        "tiers: is a list of hashes; selections: maps a tier's index to its starting quantity.",
        "Each tier is capped at the smaller of max_per_order (10) and available (100).",
        "Check out only dispatches community--manifest-ticket-tier-select:checkout with { selections, total }; the host page acts on it."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--manifest-ticket-tier-select" do
            register
            value :currency, from: :currency
          end
        end
        on :tier do
          controller :"community--manifest-ticket-tier-select" do
            target :tier
          end
        end
        on :minus do
          controller :"community--manifest-ticket-tier-select" do
            target :minus
            action :decrement, on: :click
          end
        end
        on :plus do
          controller :"community--manifest-ticket-tier-select" do
            target :plus
            action :increment, on: :click
          end
        end
        on :qty do
          controller :"community--manifest-ticket-tier-select" do
            target :qty
          end
        end
        on :checkout do
          controller :"community--manifest-ticket-tier-select" do
            target :checkout
            action :checkout, on: :click
          end
        end
        on :empty do
          controller :"community--manifest-ticket-tier-select" do
            target :empty
          end
        end
        on :filled do
          controller :"community--manifest-ticket-tier-select" do
            target :filled
          end
        end
        on :lines do
          controller :"community--manifest-ticket-tier-select" do
            target :lines
          end
        end
        on :line_template do
          controller :"community--manifest-ticket-tier-select" do
            target :line_template
          end
        end
        on :subtotal do
          controller :"community--manifest-ticket-tier-select" do
            target :subtotal
          end
        end
        on :fees do
          controller :"community--manifest-ticket-tier-select" do
            target :fees
          end
        end
        on :total do
          controller :"community--manifest-ticket-tier-select" do
            target :total
          end
        end
      end

      option :event, ActiveModel::Type::Value.new, default: {}, doc: "Hash with title, date, currency (ISO code, USD) and image (a URL)."
      option :tiers, ActiveModel::Type::Value.new, default: [], doc: "Hashes with name, price, fee, available, max_per_order, sales_end_date, description."
      option :selections, ActiveModel::Type::Value.new, default: {}, doc: "Starting quantities as tier index => quantity."
      option :show_order_summary, :boolean, default: true, doc: "Shows the order summary beside the tiers."

      part "manifest-ticket-tier-select", "The card holding the tiers and the order summary"
      part "manifest-ticket-tier-select-tier", "One tier card | states: data-selected=true when its quantity is above zero"
      part "manifest-ticket-tier-select-summary", "The order summary panel"

      private

      def event_info = (event || {}).to_h.transform_keys(&:to_sym)
      def currency = (event_info[:currency] || "USD").to_s.upcase
      def tier_list = Array(tiers).map { |tier| tier.to_h.transform_keys(&:to_sym) }
      def cap(tier) = [ tier[:max_per_order] || 10, tier[:available] || 100 ].min
      def quantity(index) = ((selections || {}).to_h.transform_keys(&:to_s)[index.to_s] || 0).to_i.clamp(0, cap(tier_list[index]))
      def lines = tier_list.each_index.select { |i| quantity(i) > 0 }
      def subtotal = lines.sum { |i| tier_list[i][:price].to_f * quantity(i) }
      def total_fees = lines.sum { |i| tier_list[i][:fee].to_f * quantity(i) }
      def total_price(tier) = tier[:price].to_f + tier[:fee].to_f

      def money(amount)
        whole, cents = format("%.2f", amount).split(".")
        "#{SYMBOLS.fetch(currency, currency + " ")}#{whole.reverse.scan(/\d{1,3}/).join(",").reverse}.#{cents}"
      end
    end
  end
end
