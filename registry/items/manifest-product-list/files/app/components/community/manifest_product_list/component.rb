# frozen_string_literal: true

module Community
  module ManifestProductList
    # A list of products in one of four layouts: list (up to four horizontal
    # cards), grid (one row of three or four tiles), carousel (one card on a
    # phone, two on a tablet, a sliding row with arrows on a desktop) and
    # picker (a multi-select table with a running total and an Add to cart
    # button). Cards show an image, a badge ("New", or a dark "-10%"), the
    # price with a struck original, a rating (grid) and an out-of-stock state.
    # Picking a card dispatches community--manifest-product-list:select with
    # { index, product }; Add to cart dispatches :add-to-cart with
    # { indexes, products }, for the page to post.
    #
    # Adapted from manifest's product-list (MIT, Copyright (c) 2026 MNFST,
    # Inc), https://github.com/mnfst/manifest.
    #
    # @example A grid in dollars
    #   <%= manifest_product_list(variant: :grid, currency: "USD", products: [
    #         { name: "Sneakers", price: 99, image: shoe_url, rating: 4.5 },
    #         { name: "Boots", price: 149, original_price: 199, badge: "-25%" }]) %>
    class Component < Poetry::Core::Component
      helper :manifest_product_list

      VARIANTS = %i[list grid carousel picker].freeze
      SYMBOLS = { "USD" => "$", "EUR" => "€", "GBP" => "£", "JPY" => "¥", "INR" => "₹", "CAD" => "CA$", "AUD" => "A$" }.freeze
      CARD_STEP = 172 # a 160px desktop carousel card plus its 12px gap

      DEMO = [
        { name: "Air Force 1 '07", description: "Nike", price: 119, image: "https://ui.manifest.build/demo/shoe-1.png", rating: 4.9, badge: "New" },
        { name: "Air Max 90", description: "Nike", price: 140, image: "https://ui.manifest.build/demo/shoe-2.png", rating: 4.8 },
        { name: "Air Max Plus", description: "Nike", price: 170, original_price: 190, image: "https://ui.manifest.build/demo/shoe-4.png", rating: 4.7, badge: "-10%" },
        { name: "Dunk Low", description: "Nike", price: 115, image: "https://ui.manifest.build/demo/shoe-3.png", rating: 4.6 },
        { name: "Jordan 1 Low", description: "Nike", price: 135, image: "https://ui.manifest.build/demo/shoe-1.png", rating: 4.8 },
        { name: "Blazer Mid", description: "Nike", price: 105, image: "https://ui.manifest.build/demo/shoe-2.png", rating: 4.5 }
      ].freeze

      AGENT_RULES = [
        "products: is a list of { name:, description:, price:, original_price:, image:, rating:, badge:, in_stock: } hashes; " \
        "in_stock: false greys a product out and blocks picking it. With no products: the demo sneakers show.",
        "A badge starting with '-' (a discount like '-10%') renders dark; any other badge renders light.",
        "list shows the first four products and grid the first columns: (3 or 4); carousel and picker show them all.",
        "Picks only dispatch community--manifest-product-list:select ({ index, product }) and :add-to-cart " \
        "({ indexes, products }); the host page posts them."
      ].freeze

      CTL = :"community--manifest-product-list"

      use_stimulus do
        on :root do
          controller CTL do
            register
            value :currency, from: :currency
            value :products, from: :products_json
            action :reapply, on: :"turbo:morph-element"
          end
        end
        on :card do
          controller(CTL) { target :card; action :choose, on: :click }
        end
        on :motion do
          controller(CTL) { target :motion }
        end
        on :dot do
          controller(CTL) { target :dot; action :go, on: :click }
        end
        on :track do
          controller(CTL) { target :track }
        end
        on :previous do
          controller(CTL) { target :previous; action :previous, on: :click }
        end
        on :next do
          controller(CTL) { target :next; action :next, on: :click }
        end
        on :pick do
          controller(CTL) { target :pick; action :toggle, on: :click }
        end
        on :row do
          controller(CTL) { action :toggleRow, on: :click }
        end
        on :pick_cell do
          controller(CTL) { target :pick }
        end
        on :all do
          controller(CTL) { target :all; action :toggleAll, on: :click }
        end
        on :summary do
          controller(CTL) { target :summary }
        end
        on :count do
          controller(CTL) { target :count }
        end
        on :total do
          controller(CTL) { target :total }
        end
        on :add do
          controller(CTL) { target :add; action :add, on: :click }
        end
      end

      option :products, ActiveModel::Type::Value.new, doc: "The products: { name:, description:, price:, original_price:, image:, rating:, badge:, in_stock: } hashes."
      option :variant, :symbol, default: :list, doc: "list, grid, carousel or picker."
      option :currency, :string, default: "EUR", doc: "The ISO currency code prices are shown in."
      option :columns, :integer, default: 4, doc: "The grid's columns from the sm breakpoint, 3 or 4 (it shows that many products)."
      option :button_label, :string, default: "Add to cart", doc: "The picker's button text."
      option :selected_index, :integer, doc: "The product chosen on first render (list, grid, carousel)."

      validates :variant, inclusion: { in: VARIANTS }
      validates :columns, inclusion: { in: [ 3, 4 ] }

      part "manifest-product-list", "The root, holding one variant's layout"
      part "manifest-product-list-card", "A product card (a button) | states: data-selected, disabled when out of stock"
      part "manifest-product-list-badge", "A card's badge | states: data-discount (it starts with '-')"
      part "manifest-product-list-dot", "A carousel dot | states: data-active"
      part "manifest-product-list-pick", "A picker checkbox (role=checkbox) | states: aria-checked"
      part "manifest-product-list-total", "The picker's footer: selection summary and Add to cart"

      private

      def items
        @items ||= Array(products.nil? ? DEMO : products).map do |raw|
          row = raw.to_h.transform_keys { _1.to_s.underscore.to_sym }
          row[:in_stock] = row.fetch(:in_stock, true) != false
          row
        end
      end

      def shown
        case variant
        when :list then items.first(4)
        when :grid then items.first(columns)
        else items
        end
      end

      def products_json
        items.map { _1.slice(:name, :description, :price, :original_price, :image, :badge, :rating, :in_stock) }.to_json
      end

      def chosen?(index) = !selected_index.nil? && selected_index == index && items[index]&.dig(:in_stock)

      def discount?(row) = row[:badge].to_s.start_with?("-")

      def tablet_max = [ items.size - 2, 0 ].max

      def desktop_max = [ items.size - 4, 0 ].max

      # en-US currency with no forced decimals, as Intl.NumberFormat formats it in the original.
      def money(value)
        number = value.to_f.round(2)
        whole, fraction = format("%.2f", number.abs).split(".")
        whole = whole.reverse.scan(/\d{1,3}/).join(",").reverse
        fraction = fraction.sub(/0+\z/, "")
        amount = fraction.empty? ? whole : "#{whole}.#{fraction}"
        code = currency.to_s.upcase
        prefix = SYMBOLS.fetch(code) { "#{code} " }
        "#{"-" if number.negative?}#{prefix}#{amount}"
      end

      def card_attributes(row, index, element)
        { type: "button", class: css(element), disabled: !row[:in_stock], "data-index": index,
          "data-selected": chosen?(index).to_s, "data-slot": "manifest-product-list-card", **stimulus_attributes_for(:card) }
      end
    end
  end
end
