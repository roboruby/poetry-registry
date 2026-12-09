# frozen_string_literal: true

module Community
  module AssistantUiElementsGeoMap
    # A paper card holding a small map of places and, under it, the places
    # as a list of buttons with their coordinates. The server drops invalid
    # coordinates as the original does (finite, latitude -90..90, longitude
    # -180..180; a route keeps its valid points and needs two), picks the
    # active place (selected_id:, else the first valid place) and frames the
    # map: one point centres at the original's zoom 13, several fit their
    # bounds with 24 px padding, none open on [0, 0] at its zoom 2 (MapLibre
    # counts one level lower for the same view). The map is mapcn-map's
    # MapLibre GL map on OpenFreeMap; the Stimulus controller
    # community--assistant-ui-elements-geo-map adds a marker per place and a
    # line per route, and a row or marker click selects that place, pans
    # the map there and dispatches
    # community--assistant-ui-elements-geo-map:select with { id }.
    #
    # Adapted from @assistant-ui/elements-geo-map (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example Three stops and the walk between them
    #   <%= assistant_ui_elements_geo_map(
    #         places: [{ id: "lx", lat: 38.7036, lng: -9.1783, label: "LX Factory", description: "Shops" }],
    #         routes: [{ id: "walk", points: [[38.7071, -9.1459], [38.7036, -9.1783]], label: "Walk" }]) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_geo_map

      CONTROLLER = :"community--assistant-ui-elements-geo-map"
      THEMES = %w[light dark auto].freeze
      # The original's zooms count 256 px tiles and MapLibre's count
      # 512 px ones, so the same view is one level lower here: the original's
      # 13 around one place is 12, and its world at 2 is 1.
      PLACE_ZOOM = 12
      WORLD_ZOOM = 1

      AGENT_RULES = [
        "places: is [{id:, lat:, lng:, label:, description:}]; routes: is [{id:, points: [[lat, lng], ...], label:}].",
        "Points are [latitude, longitude] as in the original; places with invalid coordinates are left out.",
        "Listen for community--assistant-ui-elements-geo-map:select ({ id }) to follow the person's pick."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :places, from: :places_value
            value :routes, from: :routes_value
            value :selected, from: :active_id
            action :reapply, on: "turbo:morph-element"
          end
        end
        on :map do
          controller(CONTROLLER) { target :map }
        end
        on :controls do
          controller(CONTROLLER) { target :controls }
        end
        on :loading do
          controller(CONTROLLER) { target :loading }
        end
        on :place do
          controller(CONTROLLER) { action :pick, on: :click }
        end
        on :zoom_in do
          controller(CONTROLLER) { action :zoomIn, on: :click }
        end
        on :zoom_out do
          controller(CONTROLLER) { action :zoomOut, on: :click }
        end
      end

      option :places, ActiveModel::Type::Value.new, default: [], doc: "The places: [{id:, lat:, lng:, label:, description:}]."
      option :routes, ActiveModel::Type::Value.new, default: [], doc: "Lines between points: [{id:, points: [[lat, lng], ...], label:}]."
      option :selected_id, :string, doc: "The place shown as selected; the first valid place when omitted."
      option :theme, :string, default: "auto", values: THEMES, doc: "light, dark, or auto (the page's .dark class)."
      option :map_styles, ActiveModel::Type::Value.new, doc: "{ light:, dark: } MapLibre style URLs or hashes, passed to mapcn-map; OpenFreeMap by default. Also taken as styles:."
      option :height, :integer, default: 260, doc: "The map's height in pixels."

      validates :theme, inclusion: { in: THEMES }

      # styles: is the original's name for the basemap, but Poetry's own
      # #styles (the style attributes) owns the reader, so the option is
      # map_styles: and styles: is taken as its alias.
      def initialize(attributes = {})
        attributes = attributes.to_h
        if attributes.key?(:styles) || attributes.key?("styles")
          given = attributes.key?(:styles) ? attributes[:styles] : attributes["styles"]
          attributes = attributes.except(:styles, "styles").merge(map_styles: given)
        end
        super
      end

      part "assistant-ui-elements-geo-map", "The paper card"
      part "assistant-ui-elements-geo-map-map", "The map's box, a labelled region; aria-busy until the map has loaded"
      part "assistant-ui-elements-geo-map-loading", "The \"Loading map\" text, until the map has loaded"
      part "assistant-ui-elements-geo-map-controls", "The zoom in and out buttons at the top left, hidden until the map has loaded"
      part "assistant-ui-elements-geo-map-places", "The ordered list of places"
      part "assistant-ui-elements-geo-map-place", "One place's button; aria-current=\"true\" on the selected place"
      part "assistant-ui-elements-geo-map-label", "A place's name"
      part "assistant-ui-elements-geo-map-description", "A place's description"
      part "assistant-ui-elements-geo-map-coordinates", "A place's latitude and longitude, to four places"
      part "assistant-ui-elements-geo-map-marker", "A place's marker on the map", states: { "data-selected" => "the selected place" }

      private

      def self.coordinate?(lat, lng)
        lat.is_a?(Numeric) && lng.is_a?(Numeric) && lat.to_f.finite? && lng.to_f.finite? &&
          lat.between?(-90, 90) && lng.between?(-180, 180)
      end

      # JavaScript's toFixed(4): the exact value, a tie rounded away from zero.
      def self.fixed4(number)
        rounded = number.to_r.round(4, half: :up)
        text = format("%.4f", rounded.to_f)
        number.negative? && rounded.zero? ? "-#{text}" : text
      end

      def valid_places
        @valid_places ||= Array(places).map { it.to_h.transform_keys(&:to_sym) }
                                       .select { self.class.coordinate?(it[:lat], it[:lng]) }
      end

      def valid_routes
        @valid_routes ||= Array(routes).map { it.to_h.transform_keys(&:to_sym) }.filter_map do |route|
          points = Array(route[:points]).select { |point| point.is_a?(Array) && self.class.coordinate?(point[0], point[1]) }
          route.merge(points: points.map { [ it[0].to_f, it[1].to_f ] }) if points.length > 1
        end
      end

      def active_id = (selected_id.nil? ? valid_places.first&.dig(:id) : selected_id).to_s

      def all_points
        valid_places.map { [ it[:lat].to_f, it[:lng].to_f ] } + valid_routes.flat_map { it[:points] }
      end

      def places_value
        valid_places.map { { id: it[:id].to_s, lat: it[:lat].to_f, lng: it[:lng].to_f, label: it[:label].to_s } }
      end

      def routes_value
        valid_routes.map { { id: it[:id].to_s, coordinates: it[:points].map { |lat, lng| [ lng, lat ] } } }
      end

      # mapcn-map takes [lng, lat]; several points open on their bounds.
      def map_component
        points = all_points
        view = case points.length
        when 0 then { center: [ 0, 0 ], zoom: WORLD_ZOOM }
        when 1 then { center: [ points[0][1], points[0][0] ], zoom: PLACE_ZOOM }
        else
          lats = points.map(&:first)
          lngs = points.map(&:last)
          # A first view at the bounds' centre; the controller fits them (24 px
          # padding) once the map and its box have their size.
          { center: [ (lngs.min + lngs.max) / 2, (lats.min + lats.max) / 2 ], zoom: WORLD_ZOOM }
        end
        # The card's map box is the labelled region, so the map inside it is none.
        Community::MapcnMap::Component.new(**view, theme: theme == "auto" ? nil : theme.to_sym, styles: map_styles || {},
                                           region: false, class: css(:canvas))
      end

      def map_attributes
        element_attributes(:map, { "role" => "region", "aria-label" => "Map of #{valid_places.length} places",
                                   "aria-busy" => "true", "style" => "height: #{height.to_i}px" })
      end

      def place_attributes(place)
        attrs = { "type" => "button", "data-place-id" => place[:id].to_s }
        attrs["aria-current"] = "true" if place[:id].to_s == active_id
        element_attributes(:place, attrs)
      end

      def marker_attributes(place)
        element_attributes(:marker, { "data-place-id" => place[:id].to_s, "data-selected" => (place[:id].to_s == active_id).to_s,
                                      "title" => place[:label].to_s, "aria-label" => place[:label].to_s,
                                      "role" => "button", "tabindex" => "0" }, stimulus: false)
      end

      def coordinates(place) = "#{self.class.fixed4(place[:lat])}, #{self.class.fixed4(place[:lng])}"
    end
  end
end
