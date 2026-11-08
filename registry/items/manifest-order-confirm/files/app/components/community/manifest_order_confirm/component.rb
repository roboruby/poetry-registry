# frozen_string_literal: true

module Community
  module ManifestOrderConfirm
    # An order confirmation row: product thumbnail, name, variant and quantity,
    # price with a free-shipping note, then delivery date and address beside a
    # Confirm order button. The onConfirm callback becomes confirm_url:.
    #
    # Adapted from manifest/order-confirm (MIT, Copyright (c) 2026 MNFST, Inc),
    # https://github.com/mnfst/manifest-ui.
    #
    # @example
    #   <%= manifest_order_confirm(product_name: "Air Force 1 '07", price: 299, delivery_date: "Jan 20, 2024") %>
    class Component < Poetry::Core::Component
      helper :manifest_order_confirm

      SYMBOLS = { "USD" => "$", "EUR" => "€", "GBP" => "£", "JPY" => "¥" }.freeze

      AGENT_RULES = [
        "confirm_url: is the address the original's onConfirm callback becomes; without it the button is inert."
      ].freeze

      option :product_name, :string, doc: "Name of the product."
      option :product_variant, :string, doc: "Variant such as color or size."
      option :product_image, :string, doc: "URL of the product image."
      option :quantity, :integer, default: 1, doc: "Quantity ordered."
      option :price, :decimal, doc: "Total price."
      option :delivery_date, :string, doc: "Expected delivery date, as text."
      option :delivery_address, :string, doc: "Delivery address."
      option :free_shipping, :boolean, default: true, doc: "Whether to show the Free shipping note."
      option :currency, :string, default: "USD", doc: "Currency code used to format the price."
      option :confirm_url, :string, doc: "Where Confirm order goes."
      option :loading, :boolean, default: false, doc: "Shows the Confirming... state on the button."

      part "manifest-order-confirm", "The card"
      part "manifest-order-confirm-product", "The product row"
      part "manifest-order-confirm-delivery", "The delivery row with the confirm button"

      private

      def formatted_price
        return if price.nil?
        symbol = SYMBOLS[currency.to_s.upcase]
        number = helpers.number_to_currency(price, unit: symbol || "#{currency.to_s.upcase} ")
        number
      end

      def variant_line
        [ product_variant.presence, nil ].compact.join
      end

      def show_meta? = product_variant.present? || quantity.to_i.positive?

      def button_options = confirm_url.present? && !loading ? { tag: :a, href: confirm_url } : {}
    end
  end
end
