# frozen_string_literal: true

module Community
  module MapcnChoropleth
    # A world choropleth: countries shaded by a value on a blank MapLibre
    # map, a tooltip naming the country under the pointer, zoom buttons and
    # a Low-to-High legend. It builds on mapcn_map (blank: true); the
    # server renders the box, the legend, the controls and a screen-reader
    # list of the values, and the Stimulus controller community--mapcn-choropleth
    # fetches the countries' GeoJSON, adds the fill layer, resolves the
    # theme's colours for WebGL and keeps them in step with the page's
    # .dark class.
    #
    # Adapted from mapcn's choropleth (MIT, Copyright (c) 2025 Anmoldeep Singh),
    # https://github.com/anmolsaini16/mapcn.
    #
    # @example Visitors by country
    #   <%= mapcn_choropleth(values: { "United States" => 100, "India" => 90 },
    #                        title: "Visitors by country", metric: "Visitors", class: "h-[480px]") %>
    class Component < Poetry::Core::Component
      helper :mapcn_choropleth

      CONTROLLER = :"community--mapcn-choropleth"
      WORLD = "https://cdn.jsdelivr.net/gh/nvkelso/natural-earth-vector@v5.1.2/geojson/ne_110m_admin_0_countries.geojson"
      RAMP = [ 20, 40, 60, 80 ].map { "color-mix(in oklab, var(--foreground) #{_1}%, var(--background))" }.freeze

      AGENT_RULES = [
        "values: maps the features' property: (NAME_LONG in Natural Earth by default) to a number; countries missing from it take base:.",
        "The map fills its box: give the root a height (class: \"h-[480px]\") or a parent with one.",
        "base:, ramp: (four colours, low to high) and hover: take any CSS colour, theme tokens included."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :id, from: :layer_id
            value :geojson
            value :property
            value :values, from: :values_value
            value :stops, from: :stops_value
            value :base
            value :ramp, from: :ramp_value
            value :hover
          end
        end
        on :tooltip do
          controller(CONTROLLER) { target :tooltip }
        end
        on :tooltip_name do
          controller(CONTROLLER) { target :name }
        end
        on :tooltip_value do
          controller(CONTROLLER) { target :value }
        end
        on :zoom_in do
          controller(CONTROLLER) { action :zoomIn, on: :click }
        end
        on :zoom_out do
          controller(CONTROLLER) { action :zoomOut, on: :click }
        end
      end

      option :values, ActiveModel::Type::Value.new, default: {}, doc: "{ \"Country name\" => number }, keyed by the feature's property:."
      option :title, :string, doc: "The legend's heading (\"Visitors by country\"); no heading when blank."
      option :metric, :string, default: "Value", doc: "The tooltip's label for the number."
      option :geojson, :string, default: WORLD, doc: "The GeoJSON FeatureCollection the countries come from (Natural Earth 1:110m by default)."
      option :property, :string, default: "NAME_LONG", doc: "The feature property values: is keyed by."
      option :stops, ActiveModel::Type::Value.new, doc: "Five numbers, base to the ramp's last colour; by default 0 to the largest value in even steps."
      option :base, :string, default: "var(--muted)", doc: "Fill for countries with no value."
      option :ramp, ActiveModel::Type::Value.new, default: RAMP, doc: "Four CSS colours, low to high; the foreground mixed into the background by default."
      option :hover, :string, default: "var(--foreground)", doc: "Fill for the country under the pointer, and the tooltip's dot."
      option :center, ActiveModel::Type::Value.new, default: [ 12, 28 ], doc: "[longitude, latitude] the map opens on."
      option :zoom, :float, default: 1.4, doc: "The zoom level the map opens at."
      option :min_zoom, :float, default: 1.0, doc: "The farthest the map zooms out."
      option :max_zoom, :float, default: 4.0, doc: "The closest the map zooms in."
      option :controls, :boolean, default: true, doc: "The zoom in and out buttons."

      validate :stops_are_five_numbers

      part "mapcn-choropleth", "The card-coloured box around the map and the legend"
      part "mapcn-choropleth-tooltip", "The popover that follows the pointer over a country with a value; hidden while none is"
      part "mapcn-choropleth-tooltip-name", "The hovered country's name"
      part "mapcn-choropleth-tooltip-value", "The hovered country's number"
      part "mapcn-choropleth-controls", "The zoom in and zoom out buttons at the bottom right"
      part "mapcn-choropleth-legend", "The heading, the ramp's gradient and its Low and High labels"
      part "mapcn-choropleth-list", "The values as a list, for a screen reader"

      private

      def layer_id = poetry_instance_id("mapcn-choropleth")
      def values_value = values.to_h.transform_keys(&:to_s).transform_values(&:to_f)
      def ramp_value = Array(ramp).map(&:to_s)

      def stops_value
        return Array(stops).map(&:to_f) if stops.present?

        top = values_value.values.max.to_f
        top = 1.0 unless top.positive?
        (0..4).map { top * _1 / 4 }
      end

      def stops_are_five_numbers
        return if stops.blank?
        return if stops.is_a?(Array) && stops.size == 5 && stops.all?(Numeric)

        errors.add(:stops, "must be five numbers")
      end

      def map_options
        { minZoom: min_zoom, maxZoom: max_zoom, scrollZoom: false, dragRotate: false, pitchWithRotate: false }
      end

      def map_component
        Community::MapcnMap::Component.new(
          blank: true, center: center, zoom: zoom, options: map_options, loading: true,
          label: title.presence || label(:map, "Choropleth map"),
          class: css(:map)
        )
      end

      def legend_gradient = "background-image: linear-gradient(to right, #{ramp_value.join(", ")})"
      def swatch_style = "background-color: #{hover}"
      def label(key, default) = t("community.mapcn_choropleth.#{key}", default: default)

      def ranked_values = values_value.select { |_, v| v.positive? }.sort_by { -_2 }

      def format_number(number) = helpers.number_with_delimiter(number % 1 == 0 ? number.to_i : number)
    end
  end
end
