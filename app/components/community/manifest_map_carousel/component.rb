# frozen_string_literal: true

module Community
  module ManifestMapCarousel
    # A map of places with a price marker for each and a card for each.
    # Inline (and pip), the cards ride a draggable carousel over the bottom
    # of the map; fullscreen, they stand in a list beside the map, under a
    # title, a count and a Filters panel of checkbox sections. Picking a
    # marker or a card selects that place on both sides, centres its card,
    # and dispatches community--manifest-map-carousel:select; a card with a
    # link: opens it in a new tab. The map is mapcn_map's (MapLibre GL with
    # OpenFreeMap styles that follow the page's theme).
    #
    # Adapted from manifest's map-carousel (MIT, Copyright (c) 2026 MNFST,
    # Inc), https://github.com/mnfst/manifest.
    #
    # @example Hotels, inline
    #   <%= manifest_map_carousel(locations: hotels.map { { name: _1.name, subtitle: _1.area, image: _1.photo_url,
    #         price: _1.rate, rating: _1.score, coordinates: [_1.lat, _1.lng] } }, center: [37.7749, -122.4194], zoom: 12) %>
    # @example Fullscreen, with a filter
    #   <%= manifest_map_carousel(display_mode: :fullscreen, title: "Hotels in San Francisco", locations: hotels,
    #         filters: [{ id: "area", title: "Neighborhood", options: areas, field: :subtitle }]) %>
    class Component < Poetry::Core::Component
      helper :manifest_map_carousel

      DISPLAY_MODES = %i[inline pip fullscreen].freeze
      SHOW_LIMIT = 5

      AGENT_RULES = [
        "Each location is a hash: name, subtitle, image, price, price_label, price_subtext, rating, link, and " \
        "coordinates: [latitude, longitude] (required). center: is [latitude, longitude] too, as in the original.",
        "zoom: is on the original's zoom scale (14 is a neighbourhood); the map shows it one MapLibre level lower, the same view.",
        "filters: (fullscreen) is a list of { id:, title:, options:, field:, match: }. A location passes a section when " \
        "any checked option matches it: match: ->(location, option) { ... }, or by default the location's field " \
        "(field:, else id:) equals or includes the option."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--manifest-map-carousel" do
            register
            value :mode, from: :mode_value
            action :reapply, on: :"turbo:morph-element"
          end
        end
      end

      option :locations, ActiveModel::Type::Value.new, default: [], doc: "The places: hashes of name, subtitle, image, price, price_label, price_subtext, rating, link and coordinates: [lat, lng]."
      option :center, ActiveModel::Type::Value.new, default: [ 37.7899, -122.4034 ], doc: "[latitude, longitude] the map opens on."
      option :zoom, :float, default: 14.0, doc: "The zoom the map opens at, on the original's scale."
      option :styles, ActiveModel::Type::Value.new, default: {}, doc: "{ light:, dark: } MapLibre style URLs for mapcn_map; OpenFreeMap positron and dark by default."
      option :title, :string, doc: "The heading over the list in fullscreen."
      option :filters, ActiveModel::Type::Value.new, default: [], doc: "Fullscreen filter sections: { id:, title:, options:, field:, match: }."
      option :map_height, :string, default: "504px", doc: "The height of the inline map, any CSS length."
      option :display_mode, :symbol, default: :inline, doc: "inline (map with a carousel), pip (the same) or fullscreen (list, filters and map side by side)."

      validates :display_mode, inclusion: { in: DISPLAY_MODES }

      part "manifest-map-carousel", "The root: the bordered map box inline, the split screen in fullscreen"
      part "manifest-map-carousel-marker", "A price marker on the map (a button); data-selected when its place is"
      part "manifest-map-carousel-carousel", "The draggable row of cards over the bottom of the inline map"
      part "manifest-map-carousel-card", "A place's card (a button), in the carousel or the list; data-selected when picked"
      part "manifest-map-carousel-list", "The fullscreen column: header, list and filter panel"
      part "manifest-map-carousel-filters", "The filter panel that slides over the list"

      private

      CTL = "community--manifest-map-carousel"

      def fullscreen? = display_mode == :fullscreen

      # The root's attributes with the mode's own classes (and the inline height) under the caller's.
      def mode_root_attributes
        attributes = root_attributes.transform_keys(&:to_s)
        attributes["class"] = class_names(css(fullscreen? ? :fullscreen : :inline), attributes["class"])
        attributes["style"] = [ "height: #{map_height}", attributes["style"] ].compact.join("; ") unless fullscreen?
        attributes
      end
      def mode_value = fullscreen? ? "fullscreen" : "inline"

      # Every location with string-free keys, its index and its filter matches.
      def places
        @places ||= Array(locations).each_with_index.map do |raw, index|
          place = raw.to_h.transform_keys(&:to_sym)
          lat, lng = Array(place[:coordinates]).map(&:to_f)
          place.merge(index:, lat:, lng:)
        end
      end

      def sections
        @sections ||= Array(filters).map do |raw|
          section = raw.to_h.transform_keys(&:to_sym)
          section.merge(id: section[:id].to_s, options: Array(section[:options]).map(&:to_s))
        end
      end

      def filters? = fullscreen? && sections.any?

      # The options of each section a place matches, for the controller to test against.
      def matches_for(place)
        sections.to_h do |section|
          matched = section[:options].select do |option|
            if section[:match].respond_to?(:call)
              section[:match].call(place, option)
            else
              Array(place[(section[:field] || section[:id]).to_sym]).map(&:to_s).include?(option)
            end
          end
          [ section[:id], matched ]
        end
      end

      def amount(value) = value.to_f == value.to_i ? value.to_i : value

      def marker_text(place)
        return "$#{amount(place[:price])}" unless place[:price].nil?

        place[:name].presence || t("community.manifest_map_carousel.location", default: "Location")
      end

      def card_price(place)
        place[:price_label].presence || "$#{amount(place[:price])} total"
      end

      # http and https links only.
      def safe_link(place)
        uri = URI.parse(place[:link].to_s)
        place[:link] if uri.is_a?(URI::HTTP) && uri.host.present?
      rescue URI::InvalidURIError
        nil
      end

      # MapLibre takes [lng, lat] and its zoom runs one level under the original's for the same view.
      def map_center
        lat, lng = Array(center).map(&:to_f)
        [ lng, lat ]
      end

      def map_zoom = zoom.to_f - 1

      def card_data(place)
        data = { slot: "manifest-map-carousel-card", selected: "false", index: place[:index], link: safe_link(place),
                 "#{CTL}-target": "card", "#{CTL}-index-param": place[:index] }
        if fullscreen?
          data.merge(matches: matches_for(place).to_json,
                     action: "#{CTL}#pick mouseenter->#{CTL}#hover focus->#{CTL}#hover mouseleave->#{CTL}#unhover blur->#{CTL}#unhover")
        else
          data.merge(action: "#{CTL}#pickCard")
        end
      end

      def map_label = t("community.manifest_map_carousel.map", default: "Map of the locations")
    end
  end
end
