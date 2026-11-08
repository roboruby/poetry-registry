# frozen_string_literal: true

module Community
  module ManifestPaymentConfirmed
    # A payment confirmation card: a success mark and "Payment confirmed" with
    # the order number, the product image and name, the price, the delivery
    # date and a track order button. The default variant is the detailed card
    # with a header; :compressed is a compact inline row. Both switch to a
    # stacked layout under the sm breakpoint. The onTrackOrder callback in the
    # original becomes track_url:.
    #
    # Adapted from manifest/payment-confirmed (MIT, Copyright (c) 2026 MNFST,
    # Inc), https://github.com/mnfst/manifest.
    #
    # @example
    #   <%= manifest_payment_confirmed(order_id: "ORD-5678", product_name: "Running Shoes", price: 129.99, currency: "USD") %>
    class Component < Poetry::Core::Component
      helper :manifest_payment_confirmed

      SYMBOLS = { "EUR" => "€", "USD" => "$", "GBP" => "£", "JPY" => "¥", "CAD" => "CA$", "AUD" => "A$" }.freeze

      AGENT_RULES = [
        "track_url: is the address the original's onTrackOrder callback becomes; without it the button renders inert."
      ].freeze

      option :order_id, :string, doc: "The order reference shown in the header."
      option :product_name, :string, doc: "The purchased product's name."
      option :product_description, :string, doc: "Variant details, shown in the default variant only."
      option :product_image, :string, doc: "The product image address."
      option :price, :decimal, doc: "The total paid."
      option :delivery_date, :string, doc: "The expected delivery date, as text."
      option :track_url, :string, doc: "Where Track order goes."
      option :variant, :string, default: "default", values: %w[default compressed], doc: "default is the detailed card, compressed the compact row."
      option :currency, :string, default: "EUR", doc: "The currency code the price is formatted in."

      part "manifest-payment-confirmed", "The card"

      private

      def compressed? = variant.to_s == "compressed"

      def money
        return if price.nil?
        symbol = SYMBOLS[currency.to_s.upcase]
        number = ActiveSupport::NumberHelper.number_to_delimited(format("%.2f", price))
        symbol ? "#{symbol}#{number}" : "#{currency.to_s.upcase} #{number}"
      end

      def link_options = track_url.present? ? { tag: :a, href: track_url } : {}

      def alt = product_name.presence || "Product image"
    end
  end
end
