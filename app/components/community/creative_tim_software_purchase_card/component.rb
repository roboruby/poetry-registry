# frozen_string_literal: true

module Community
  module CreativeTimSoftwarePurchaseCard
    # A software purchase waiting on a decision, on a card: the software's
    # name with its pricing type as a badge, then four rows (the start date,
    # the seats, the pricing type, and the monthly cost or the price), then
    # Discard and Approve. Given approve_url: or discard_url:, that button
    # submits a form to it carrying the host's CSRF token, by POST unless
    # approve_method: or discard_method: names another; without a URL it is
    # a plain button.
    #
    # Adapted from Creative Tim's software-purchase-card (MIT, Copyright (c)
    # 2025 Creative Tim), https://github.com/creativetimofficial/ui.
    #
    # @example A request a manager approves or discards
    #   <%= creative_tim_software_purchase_card(software_name: purchase.name, start_date: purchase.starts_on,
    #         seats: purchase.seats, pricing_type: "per-seat", price: number_to_currency(purchase.monthly_cost, precision: 0),
    #         approve_url: approve_purchase_path(purchase), discard_url: purchase_path(purchase), discard_method: :delete) %>
    class Component < Poetry::Core::Component
      helper :creative_tim_software_purchase_card

      PRICING_TYPES = %w[per-seat flat-rate usage-based].freeze
      PRICING_LABELS = { "per-seat" => "Per Seat", "flat-rate" => "Flat Rate", "usage-based" => "Usage Based" }.freeze
      METHODS = %i[post patch put delete].freeze

      AGENT_RULES = [
        "pricing_type: is per-seat, flat-rate or usage-based; per-seat labels the price Monthly Cost, the others Price.",
        "price: is shown as given: format the currency before passing it.",
        "approve_url: and discard_url: make each button submit a form (POST, or approve_method: / discard_method:); " \
        "without them the buttons are plain buttons."
      ].freeze

      option :software_name, :string, default: "Enterprise Cloud Suite", doc: "The software being bought, as the card's title."
      option :start_date, :date, default: "2025-01-15", doc: "When the subscription starts: a Date or an ISO 8601 string, shown as January 15, 2025."
      option :seats, :integer, default: 50, doc: "The number of users the purchase covers."
      option :pricing_type, :string, default: "per-seat", doc: "per-seat, flat-rate or usage-based; shown in the badge and its own row."
      option :price, :string, default: "$2,500", doc: "The cost as it should read, currency included."
      option :approve_url, :string, doc: "Where Approve submits; a plain button without it."
      option :approve_method, :symbol, default: :post, doc: "The method Approve submits with: post, patch, put or delete."
      option :discard_url, :string, doc: "Where Discard submits; a plain button without it."
      option :discard_method, :symbol, default: :post, doc: "The method Discard submits with: post, patch, put or delete."

      validates :start_date, presence: true
      validates :pricing_type, inclusion: { in: PRICING_TYPES }
      validates :approve_method, :discard_method, inclusion: { in: METHODS }

      part "creative-tim-software-purchase-card", "The root, as wide as the card (max-w-md)"
      part "creative-tim-software-purchase-card-row", "One detail row: a muted icon beside a label over its value"

      private

      def pricing_label = text_for("pricing_types.#{pricing_type.underscore}", PRICING_LABELS.fetch(pricing_type))

      # [icon, label, value, the value's element] for each row, in the original's order.
      def rows
        [
          [ :calendar, text_for(:start_date, "Start Date"), l(start_date, format: text_for(:date_format, "%B %-d, %Y")), :value ],
          [ :users, text_for(:seats, "Seats"), seats_text, :value ],
          [ :"credit-card", text_for(:pricing_type, "Pricing Type"), pricing_label, :value ],
          [ :"dollar-sign", price_label, price, :price ]
        ]
      end

      # "50 users", "1 user".
      def seats_text
        t("community.creative_tim_software_purchase_card.seats_value", count: seats, default: seats == 1 ? "%{count} user" : "%{count} users")
      end

      # A per-seat price is a monthly cost; the others are a price.
      def price_label = pricing_type == "per-seat" ? text_for(:monthly_cost, "Monthly Cost") : text_for(:price, "Price")

      # [label, url, method, variant] for each button: Discard, then Approve.
      def decisions
        [
          [ text_for(:discard, "Discard"), discard_url, discard_method, :outline ],
          [ text_for(:approve, "Approve"), approve_url, approve_method, :default ]
        ]
      end

      def text_for(key, default) = t("community.creative_tim_software_purchase_card.#{key}", default:)
    end
  end
end
