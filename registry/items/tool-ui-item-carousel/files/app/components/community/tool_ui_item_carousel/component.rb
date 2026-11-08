# frozen_string_literal: true

module Community
  module ToolUiItemCarousel
    # A row of item cards an assistant found (products, places, playlists),
    # in a bordered panel that scrolls sideways with snap: an optional title
    # and description, then square cards with an image or a colour swatch,
    # a name, a subtitle and optional action buttons. From a medium panel
    # width, frosted previous and next buttons appear at the edges while
    # there is more to scroll and page by about four fifths of the view
    # (one card at a time below 640px). With no items it shows "No items
    # to display".
    #
    # Clicks become events, not callbacks: with clickable: true each card
    # is a button dispatching community--tool-ui-item-carousel:item with
    # { itemId }, and an action button dispatches
    # community--tool-ui-item-carousel:action with { itemId, actionId }.
    #
    # Adapted from tool-ui's item-carousel (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example The products a shopping tool returned
    #   <%= tool_ui_item_carousel(id: "shop-1", title: "Running shoes", clickable: true,
    #         items: results.map { { id: _1.sku, name: _1.name, subtitle: _1.price, image: _1.image_url,
    #                                actions: [{ id: "add", label: "Add to cart" }] } }) %>
    class Component < Poetry::Core::Component
      helper :tool_ui_item_carousel

      AGENT_RULES = [
        "items: is a list of hashes with id and name (required), and subtitle, image (a URL), color (a CSS colour for the swatch when there is no image) and actions (optional).",
        "An action is { id:, label: } with optional variant (default, secondary, outline, ghost, destructive), icon (a lucide name) and disabled.",
        "Cards and actions only dispatch community--tool-ui-item-carousel:item and :action; the host page does the work."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--tool-ui-item-carousel" do
            register
          end
        end
        on :viewport do
          controller :"community--tool-ui-item-carousel" do
            target :viewport
            action :scrolled, on: :scroll
          end
        end
        on :item do
          controller :"community--tool-ui-item-carousel" do
            target :item
          end
        end
        on :previous do
          controller :"community--tool-ui-item-carousel" do
            target :previous
            action :previous, on: :click
          end
        end
        on :next do
          controller :"community--tool-ui-item-carousel" do
            target :next
            action :next, on: :click
          end
        end
        on :open do
          controller :"community--tool-ui-item-carousel" do
            action :open, on: :click
          end
        end
        on :item_action do
          controller :"community--tool-ui-item-carousel" do
            action :act, on: :click
          end
        end
      end

      option :items, ActiveModel::Type::Value.new, default: [],
        doc: "The items: hashes with id and name, and optional subtitle, image, color and actions [{ id:, label:, variant:, icon:, disabled: }]."
      option :id, :string, doc: "The tool call's id, written to data-tool-ui-id."
      option :title, :string, doc: "The heading above the row."
      option :description, :string, doc: "A line below the heading."
      option :clickable, :boolean, default: false,
        doc: "Makes each card a button that dispatches community--tool-ui-item-carousel:item with its id."

      part "tool-ui-item-carousel", "The panel root"
      part "tool-ui-item-carousel-header", "The title and description"
      part "tool-ui-item-carousel-viewport", "The scroll-snap row (role=list)"
      part "tool-ui-item-carousel-item", "One list item holding a card"
      part "tool-ui-item-carousel-card", "One item's card"
      part "tool-ui-item-carousel-media", "The square image or colour swatch"
      part "tool-ui-item-carousel-actions", "A card's action buttons"
      part "tool-ui-item-carousel-previous", "The previous button | states: data-visible (there is more to the left)"
      part "tool-ui-item-carousel-next", "The next button | states: data-visible (there is more to the right)"

      Action = Data.define(:id, :label, :variant, :icon, :disabled)
      Item = Data.define(:id, :name, :subtitle, :image, :color, :actions)

      VARIANTS = %i[default secondary outline ghost destructive].freeze
      PARAM = "data-community--tool-ui-item-carousel"

      private

      def root_attributes = super({ "data-tool-ui-id" => id }.compact)

      def entries
        @entries ||= Array(items).map do |raw|
          item = raw.to_h.symbolize_keys
          actions = Array(item[:actions]).map do |action_raw|
            action = action_raw.to_h.symbolize_keys
            variant = action[:variant].presence&.to_sym
            Action.new(id: action[:id].to_s, label: action[:label].to_s, variant: VARIANTS.include?(variant) ? variant : :default,
                       icon: action[:icon].presence, disabled: action[:disabled] == true)
          end
          Item.new(id: item[:id].to_s, name: item[:name].to_s, subtitle: item[:subtitle].presence, image: item[:image].presence,
                   color: safe_color(item[:color]), actions: actions)
        end
      end

      def header? = title.present? || description.present?

      def open_attributes(item)
        { "type" => "button", "aria-label" => t("community.tool_ui_item_carousel.view", name: item.name, default: "View item: %{name}"),
          "#{PARAM}-item-id-param" => item.id }
      end

      def action_attributes(item, action)
        { "#{PARAM}-item-id-param" => item.id, "#{PARAM}-action-id-param" => action.id }
      end

      def nav_attributes(direction)
        { "aria-hidden" => "true", "tabindex" => "-1", **stimulus_attributes_for(direction) }
      end

      def swatch_attributes(item)
        { "role" => "img", "aria-label" => item.name, "class" => class_names(css(:swatch), (css(:zoom) if clickable)),
          "style" => ("background-color: #{item.color}" if item.color) }.compact
      end

      # A colour name, hex or function such as oklch(...) or var(--chart-2).
      def safe_color(color)
        value = color.to_s.strip
        value if value.match?(/\A[#\w\s(),.%\/-]+\z/)
      end
    end
  end
end
