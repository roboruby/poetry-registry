# frozen_string_literal: true

module Community
  module ToolUiGeoMap
    # A map a tool's payload fills: a mapcn_map (MapLibre GL, OpenFreeMap's
    # positron and dark styles by default) fitted to the markers and routes,
    # or centred where the payload says, with dot, emoji or image markers, a
    # label tooltip on hover and focus (or always), a popup with the label
    # and description on click, routes drawn as line layers with their own
    # tooltip and popup, markers gathered into clusters when clustering: is
    # on, an optional title card and zoom buttons. The server renders the frame, the title
    # card, the zoom bar and the map opened on the fitted view; the
    # controller refits to the real width, places the markers from their
    # templates and adds the routes once the map has loaded.
    #
    # Adapted from tool-ui's geo-map (MIT, Copyright (c) 2026 AgentbaseAI
    # Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example Places a tool found
    #   <%= tool_ui_geo_map(title: "Coffee near Union Square", markers: [
    #         { lat: 37.7879, lng: -122.4075, label: "Sightglass", description: "Single-origin pour-overs." }
    #       ]) %>
    class Component < Poetry::Core::Component
      helper :tool_ui_geo_map

      TILE = 256
      HEIGHT = 320
      # The width the server fits to; the controller refits to the real one.
      NOMINAL_WIDTH = 320
      # Zooms are on the original's scale, as tool-ui's payload gives them; MapLibre's
      # 512 px tiles put the same view one level lower.
      MIN_ZOOM = 1
      MAX_ZOOM = 18
      SINGLE_ZOOM = 13
      DEFAULT_PADDING = 32
      DEFAULT_CENTER = [ 20.0, 0.0 ].freeze
      DEFAULT_ZOOM = 2
      THEMES = [ nil, :light, :dark ].freeze
      TOOLTIPS = %w[none hover always].freeze

      Marker = Data.define(:index, :id, :lat, :lng, :label, :description, :tooltip, :icon, :half)
      Route = Data.define(:index, :id, :points, :label, :description, :tooltip, :color, :weight, :opacity, :dash)

      AGENT_RULES = [
        "markers: is a list of hashes with lat and lng, and optionally id, label, description, tooltip (none, hover, always) " \
        "and icon ({type: dot, color, border_color, radius}, {type: emoji, value, size, bg_color}, {type: image, url, width, height}).",
        "routes: is a list of hashes with points (lat and lng, two or more), and optionally id, label, description, " \
        "tooltip (none, hover, always), color, weight, opacity and dash_array.",
        "clustering: {enabled: true, radius, max_zoom, min_points} gathers nearby markers into numbered clusters; off by default.",
        "viewport: is {mode: fit, padding, max_zoom, target: markers|routes|all} (the default) or {mode: center, center: {lat, lng}, zoom}.",
        "Keys may be camelCase as tool-ui sends them or snake_case. styles: { light:, dark: } takes MapLibre style URLs."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--tool-ui-geo-map" do
            register
            value :bounds, from: :bounds_value
            value :padding, from: :padding_value
            value :max_zoom, from: :max_zoom_value
            value :routes, from: :routes_value
            value :clustering, from: :clustering_value
            action :keydown, on: :keydown
            action :morphed, on: :"turbo:morph-element"
          end
        end
        on :marker do
          controller :"community--tool-ui-geo-map" do
            target :marker
          end
        end
        on :pin do
          controller :"community--tool-ui-geo-map" do
            action :press, on: :pointerdown
            action :toggle, on: :click
          end
        end
        on :route do
          controller :"community--tool-ui-geo-map" do
            target :route
          end
        end
        on :cluster do
          controller :"community--tool-ui-geo-map" do
            target :cluster
          end
        end
        on :close do
          controller :"community--tool-ui-geo-map" do
            action :close, on: :click
          end
        end
        on :zoom_in do
          controller :"community--tool-ui-geo-map" do
            target :zoom_in
            action :zoom_in, on: :click
          end
        end
        on :zoom_out do
          controller :"community--tool-ui-geo-map" do
            target :zoom_out
            action :zoom_out, on: :click
          end
        end
      end

      option :markers, ActiveModel::Type::Value.new, required: true, doc: "The places to pin: hashes with lat, lng and optionally id, label, description, tooltip and icon."
      option :routes, ActiveModel::Type::Value.new, default: [],
                                                     doc: "Lines to draw: hashes with points (lat and lng) and optionally id, label, description, " \
                                                          "tooltip (none, hover, always), color, weight, opacity and dash_array."
      option :clustering, ActiveModel::Type::Value.new,
             doc: "{ enabled: true, radius:, max_zoom:, min_points: }: gathers markers that sit close together into a numbered " \
                  "cluster, as the original's (radius 60, max_zoom 16, min_points 2); off by default."
      option :title, :string, doc: "The title on the card over the top left of the map."
      option :description, :string, doc: "A line below the title."
      option :viewport, ActiveModel::Type::Value.new, doc: "How the map frames itself: {mode: fit, padding, max_zoom, target} or {mode: center, center: {lat, lng}, zoom}."
      option :show_zoom_control, :boolean, default: true, doc: "Shows the zoom in and out buttons at the top right."
      option :theme, :symbol, doc: "Forces the light or dark map; by default it follows the page's dark class."
      option :styles, ActiveModel::Type::Value.new, default: {}, doc: "{ light:, dark: }: MapLibre style URLs or hashes; OpenFreeMap positron and dark by default."

      validates :theme, inclusion: { in: THEMES }

      part "tool-ui-geo-map", "The root"
      part "tool-ui-geo-map-marker", "One marker, its tooltip and its popup"
      part "tool-ui-geo-map-tooltip", "A marker's label on hover, focus or always"
      part "tool-ui-geo-map-popup", "A marker's or a route's label and description, opened on click"
      part "tool-ui-geo-map-route", "A route's tooltip, at the middle of its line, and its popup, at the click",
           states: { "data-hover" => "while the pointer is over the route's line", "data-open" => "while its popup is open" }
      part "tool-ui-geo-map-cluster", "A numbered cluster of markers; a click zooms in until it parts"
      part "tool-ui-geo-map-header", "The title card"
      part "tool-ui-geo-map-zoom", "The zoom buttons"

      private

      def options_hash(value) = (value.respond_to?(:to_h) ? value.to_h : {}).to_h { |key, item| [ key.to_s.underscore, item ] }

      def number(value) = Float(value, exception: false)

      def map_component
        Community::MapcnMap::Component.new(
          center: center_value, zoom: (zoom_value - 1).to_f, theme: theme, styles: styles, label: map_label,
          options: { minZoom: MIN_ZOOM - 1, maxZoom: MAX_ZOOM - 1, attributionControl: {} }
        )
      end

      # Zoom-0 world pixels for a latitude and longitude (Web Mercator).
      def project(lat, lng)
        sin = Math.sin(lat.clamp(-85.05112878, 85.05112878) * Math::PI / 180)
        [ (lng + 180) / 360.0 * TILE, (0.5 - (Math.log((1 + sin) / (1 - sin)) / (4 * Math::PI))) * TILE ]
      end

      def unproject(x, y)
        lng = (x / TILE * 360) - 180
        lat = Math.atan(Math.sinh(Math::PI * (1 - (2 * y / TILE)))) * 180 / Math::PI
        [ lat, lng ]
      end

      def view = @view ||= options_hash(viewport)

      def place_markers
        Array(markers).each_with_index.filter_map do |raw, index|
          data = options_hash(raw)
          lat = number(data["lat"])
          lng = number(data["lng"])
          next unless lat && lng

          icon = options_hash(data["icon"])
          icon = {} if icon["type"] == "image" && !safe_url?(icon["url"])
          Marker.new(index:, id: data["id"].presence || "marker-#{index}", lat:, lng:, label: data["label"].presence,
                     description: data["description"].presence, tooltip: TOOLTIPS.include?(data["tooltip"].to_s) ? data["tooltip"].to_s : "hover",
                     icon:, half: icon_half(icon))
        end
      end

      def place_routes
        Array(routes).each_with_index.filter_map do |raw, index|
          data = options_hash(raw)
          points = Array(data["points"]).filter_map do |point|
            point = options_hash(point)
            lat = number(point["lat"])
            lng = number(point["lng"])
            [ lng, lat ] if lat && lng
          end
          next if points.size < 2

          Route.new(index:, id: data["id"].presence || "route-#{index}", points:, label: data["label"].presence,
                    description: data["description"].presence,
                    tooltip: TOOLTIPS.include?(data["tooltip"].to_s) ? data["tooltip"].to_s : "hover",
                    color: data["color"].presence || "var(--primary)", weight: number(data["weight"]) || 3,
                    opacity: number(data["opacity"]) || 0.85, dash: data["dash_array"].presence)
        end
      end

      def placed_markers = @placed_markers ||= place_markers
      def placed_routes = @placed_routes ||= place_routes

      def routes_value = placed_routes.map(&:to_h)

      # The original's clustering settings, in its units: the controller
      # gathers the clusters as it does.
      def clustering_value
        config = options_hash(clustering)
        return {} unless config["enabled"] == true

        { radius: (number(config["radius"]) || 60).clamp(20, 120), max_zoom: (number(config["max_zoom"]) || 16).clamp(1, 22).to_i,
          min_points: (number(config["min_points"]) || 2).clamp(2, 20).to_i }
      end

      def clustering? = clustering_value.any?

      def cluster_label = t("community.tool_ui_geo_map.cluster", default: "Cluster containing {count} locations")

      def icon_half(icon)
        case icon["type"]
        when "emoji" then (number(icon["size"]) || 24) / 2
        when "image" then (number(icon["height"]) || 28) / 2
        else (number(icon["radius"]) || 7) + 1
        end
      end

      def safe_url?(value)
        uri = URI.parse(value.to_s)
        uri.is_a?(URI::HTTP) && uri.host.present?
      rescue URI::InvalidURIError
        false
      end

      def center_mode? = view["mode"].to_s == "center"
      def padding_value = number(view["padding"]) || DEFAULT_PADDING
      def original_max_zoom = (number(view["max_zoom"]) || MAX_ZOOM).clamp(MIN_ZOOM, MAX_ZOOM).to_i
      def max_zoom_value = original_max_zoom - 1

      # The [lng, lat] points the view fits, by target, falling back to the markers.
      def fit_points
        @fit_points ||= begin
          target = view["target"].presence || "all"
          markers = placed_markers.map { [ _1.lng, _1.lat ] }
          lines = placed_routes.flat_map(&:points)
          chosen = { "markers" => markers, "routes" => lines }.fetch(target, markers + lines)
          chosen.presence || markers
        end
      end

      # [west, south, east, north], or [] when centred or a single point.
      def bounds_value
        return [] if center_mode? || fit_points.size < 2

        lngs, lats = fit_points.transpose
        [ lngs.min, lats.min, lngs.max, lats.max ].map { _1.round(6) }
      end

      # [lng, lat] the map opens on.
      def center_value = view_state.first(2).map { _1.round(6) }
      # The opening zoom, on the original's scale.
      def zoom_value = view_state.last

      # [lng, lat, zoom].
      def view_state
        @view_state ||= if center_mode?
                          center = options_hash(view["center"])
                          [ number(center["lng"]) || DEFAULT_CENTER[1], number(center["lat"]) || DEFAULT_CENTER[0],
                           (number(view["zoom"]) || DEFAULT_ZOOM).clamp(MIN_ZOOM, MAX_ZOOM).to_i ]
        elsif bounds_value.any?
                          fit_state
        elsif fit_points.one?
                          [ *fit_points.first, [ SINGLE_ZOOM, original_max_zoom ].min ]
        else
                          [ DEFAULT_CENTER[1], DEFAULT_CENTER[0], DEFAULT_ZOOM ]
        end
      end

      # The original's fit to bounds at the nominal size: whole zooms, padding on both sides.
      def fit_state
        west, south, east, north = bounds_value
        min_x, min_y = project(north, west)
        max_x, max_y = project(south, east)
        room = [ NOMINAL_WIDTH, HEIGHT ].map { [ _1 - (2 * padding_value), 1 ].max }
        scales = [ room[0] / [ max_x - min_x, 1e-9 ].max, room[1] / [ max_y - min_y, 1e-9 ].max ]
        zoom = Math.log2(scales.min).floor.clamp(MIN_ZOOM, original_max_zoom)
        lat, lng = unproject((min_x + max_x) / 2, (min_y + max_y) / 2)
        [ lng, lat, zoom ]
      end

      def map_label = [ title, description ].compact_blank.join(". ").presence || "Geographic map"

      def marker_label(marker)
        [ marker.label, marker.description ].compact.join(". ").presence || format("Marker at %.4f, %.4f", marker.lat, marker.lng)
      end

      def marker_style(marker) = "--tool-ui-geo-map-half: #{marker.half}px;"

      def tooltip_text(marker) = marker.label || marker.description
      def popup?(marker) = marker.label || marker.description

      def route_overlay?(route) = (route.tooltip != "none" && tooltip_text(route)) || popup?(route)

      # The original's circle of radius r with a 2px stroke centred on its
      # edge spans r * 2 + 2; the border here sits inside the box.
      def dot_style(icon)
        size = ((number(icon["radius"]) || 7) * 2) + 2
        "width: #{size}px; height: #{size}px; background: #{icon["color"].presence || "var(--primary)"}; " \
          "border-color: #{icon["border_color"].presence || "var(--border)"};"
      end

      def emoji_style(icon)
        size = number(icon["size"]) || 24
        "width: #{size}px; height: #{size}px; font-size: #{(size * 0.62).round}px; background: #{icon["bg_color"].presence || "var(--card)"}; " \
          "border-color: #{icon["border_color"].presence || "var(--border)"};"
      end

      def image_style(icon)
        width = number(icon["width"]) || 28
        height = number(icon["height"]) || 28
        "width: #{width}px; height: #{height}px; border-radius: #{number(icon["border_radius"]) || ([ width, height ].min / 2)}px; " \
          "border-color: #{icon["border_color"].presence || "var(--border)"};"
      end
    end
  end
end
