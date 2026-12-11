# frozen_string_literal: true

module Community
  module CultUiIllustrationCardGrid
    # A bordered grid of feature cards, each a title, a description and an
    # illustration pinned to the card's foot. Two cards sit in two columns
    # from the lg breakpoint, any other count in three; below lg the cards
    # stack with a rule between them. With no items it shows three cards
    # about a model gateway, drawn with the gateway endpoint, svg and route
    # illustrations.
    #
    # Adapted from cult-ui's illustration-card-grid (MIT, Copyright (c)
    # 2023 Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example The three default cards
    #   <%= cult_ui_illustration_card_grid %>
    #
    # @example Two cards of your own
    #   <%= cult_ui_illustration_card_grid do |grid| %>
    #     <% grid.with_item(title: "One API key", description: "Every model, one bill.") do %>
    #       <%= cult_ui_gateway_endpoint_illustration %>
    #     <% end %>
    #     <% grid.with_item(title: "List price", description: "No platform fees.") do %>
    #       <%= cult_ui_gateway_route_illustration %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_illustration_card_grid

      AGENT_RULES = [
        "Each with_item takes title:, description: and its illustration as the block; give none and the three gateway cards render.",
        "card_class:, content_class:, title_class:, description_class: and illustration_class: reach every card; the same names on an item reach that card, and class: on an item reaches its card."
      ].freeze

      DEFAULT_ITEMS = [
        { id: :endpoint, title: "One API key, hundreds of models",
          description: "Unified billing and observability across your entire AI stack, with text, image, and video models." },
        { id: :overhead, title: "Built-in failovers, better uptime",
          description: "Automatic fallbacks during provider outages so your app stays up even when a model goes down." },
        { id: :route, title: "No markup, just list price",
          description: "Pay exactly what providers charge with no platform fees." }
      ].freeze

      option :card_class, :string, default: nil, doc: "Classes added to every card."
      option :content_class, :string, default: nil, doc: "Classes added to every card's text block."
      option :title_class, :string, default: nil, doc: "Classes added to every title."
      option :description_class, :string, default: nil, doc: "Classes added to every description."
      option :illustration_class, :string, default: nil, doc: "Classes added to every illustration area."

      renders_many :items,
                   doc: "One card: title:, description:, class:, content_class:, title_class:, description_class: " \
                        "and illustration_class:; the block is its illustration.",
                   renders: lambda { |title:, description:, **attrs, &block|
                     entries << { title: title, description: description, attrs: attrs, illustration: block }
                     nil
                   }

      part "cult-ui-illustration-card-grid", "The bordered grid"
      part "cult-ui-illustration-card-grid-item", "One card"
      part "cult-ui-illustration-card-grid-content", "A card's title and description"
      part "cult-ui-illustration-card-grid-title", "A card's heading"
      part "cult-ui-illustration-card-grid-description", "A card's description"
      part "cult-ui-illustration-card-grid-illustration", "The illustration area at the card's foot"

      private

      # The cards in declaration order, or the three defaults.
      def entries
        @entries ||= []
      end

      def cards
        items? ? entries : DEFAULT_ITEMS
      end

      def columns_variant = cards.length == 2 ? :two : :three

      # The illustration of a default card, by its id.
      def default_illustration(id)
        case id
        when :endpoint then helpers.cult_ui_gateway_endpoint_illustration
        when :overhead then helpers.cult_ui_gateway_svg_illustration
        else helpers.cult_ui_gateway_route_illustration
        end
      end

      def card_illustration(card)
        card[:illustration] ? capture(&card[:illustration]) : default_illustration(card[:id])
      end

      def card_attributes(card, last)
        attrs = (card[:attrs] || {}).transform_keys(&:to_s)
        classes = [ (last ? nil : css(:item_divided)), card_class, attrs.delete("class") ].compact.join(" ")
        element_attributes(:item, attrs.except("content_class", "title_class", "description_class", "illustration_class")
                                       .merge("class" => css(:item, class: classes)))
      end

      def part_class(card, key, shared)
        [ shared, (card[:attrs] || {})[key] ].compact.join(" ").presence
      end
    end
  end
end
