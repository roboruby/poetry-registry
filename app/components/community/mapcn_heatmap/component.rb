# frozen_string_literal: true

module Community
  module MapcnHeatmap
    # A globe heatmap of point data: a mapcn_map on the globe projection,
    # a heat layer that fades into magnitude-sized circles as you zoom in,
    # and a legend card with the colour ramp from low to high. The server
    # renders the map box and the legend; the Stimulus controller
    # community--mapcn-heatmap adds the GeoJSON source and both layers once
    # the map has loaded, and again after every theme swap.
    #
    # The colours are the original's yellow to red unless colors: gives
    # five others: any CSS colours, theme tokens included, which the
    # controller resolves to RGB for MapLibre.
    #
    # Adapted from mapcn's heatmap (MIT, Copyright (c) 2025 Anmoldeep Singh),
    # https://github.com/anmolsaini16/mapcn.
    #
    # @example The earthquakes of the original
    #   <%= mapcn_heatmap(class: "h-[480px]") %>
    # @example In the theme's chart ramp
    #   <%= mapcn_heatmap(colors: %w[var(--chart-1) var(--chart-2) var(--chart-3) var(--chart-4) var(--chart-5)], class: "h-80") %>
    class Component < Poetry::Core::Component
      helper :mapcn_heatmap

      EARTHQUAKES = "https://maplibre.org/maplibre-gl-js/docs/assets/earthquakes.geojson"
      # The original's ramp, from low to high.
      COLORS = %w[#fff7bc #fee391 #fec44f #fe9929 #d7301f].freeze

      AGENT_RULES = [
        "The heatmap fills its box: give the root a height (class: \"h-[480px]\").",
        "data: is a GeoJSON URL or a GeoJSON hash of points; weight_property: names the numeric property " \
        "(\"mag\" by default) that weights the heat and sizes the circles, from 0 to weight_max:.",
        "colors: takes five CSS colours from low to high: the original's yellow to red by default, " \
        "var(--chart-1) to var(--chart-5) to follow the theme."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--mapcn-heatmap" do
            register
            value :data, from: :data_value
            value :colors, from: :colors_value
            value :property, from: :weight_property
            value :max, from: :weight_max
          end
        end
      end

      option :data, ActiveModel::Type::Value.new, default: EARTHQUAKES, doc: "A GeoJSON URL, or a GeoJSON hash of points."
      option :weight_property, :string, default: "mag", doc: "The numeric feature property that weights the heat and sizes the circles."
      option :weight_max, :float, default: 6.0, doc: "The property value that counts as the hottest."
      option :colors, ActiveModel::Type::Value.new, default: COLORS, doc: "Five CSS colours from low to high density; the original's yellow to red by default."
      option :title, :string, doc: "The legend's heading; \"Global Earthquakes Heatmap\" by default."
      option :center, ActiveModel::Type::Value.new, default: [ -113, 43 ], doc: "[longitude, latitude] the globe opens on."
      option :zoom, :float, default: 3.2, doc: "The zoom level the map opens at."
      option :pitch, :float, default: 24.0, doc: "Tilt in degrees."
      option :map, ActiveModel::Type::Value.new, default: {}, doc: "Further mapcn_map options (theme:, styles:, options:, ...)."

      part "mapcn-heatmap", "The root: a card-coloured box the map fills, the legend over its corner"
      part "mapcn-heatmap-legend", "The legend card: heading, colour ramp, Low and High"
      part "mapcn-heatmap-ramp", "The gradient bar of the five colours"

      private

      def data_value = data.is_a?(Hash) ? data.to_json : data.to_s
      def colors_value = Array(colors).map(&:to_s)
      def ramp_style = "background-image: linear-gradient(to right, #{colors_value.join(", ")})"
      def legend_title = title.presence || t("community.mapcn_heatmap.title", default: "Global Earthquakes Heatmap")

      def map_component
        settings = map.to_h.transform_keys(&:to_sym)
        Community::MapcnMap::Component.new(
          center: center, zoom: zoom, pitch: pitch, projection: :globe, label: legend_title,
          **settings.except(:options), options: { minZoom: 1.2, maxZoom: 8 }.merge(settings.fetch(:options, {}).to_h)
        )
      end
    end
  end
end
