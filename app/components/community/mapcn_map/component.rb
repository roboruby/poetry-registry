# frozen_string_literal: true

module Community
  module MapcnMap
    # A MapLibre GL map that fills its box and follows the page's theme:
    # OpenFreeMap's positron style in light, its dark style in dark, or any
    # MapLibre style a host passes. The server renders the box, a loader
    # and whatever parts the block holds (markers, popups, routes, controls
    # from the items that build on this one); the Stimulus controller
    # community--mapcn-map loads MapLibre, mounts the map under them, swaps
    # the style when the theme changes, and hides the loader once the
    # style has loaded.
    #
    # Parts reach the map through `whenMap(element)` exported by the
    # controller module, or the load, style-load, move and error events
    # it dispatches on the root (see the controller's header).
    #
    # Adapted from mapcn's map (MIT, Copyright (c) 2025 Anmoldeep Singh),
    # https://github.com/anmolsaini16/mapcn.
    #
    # @example New York, in a box 420 pixels tall
    #   <%= mapcn_map(center: [-74.006, 40.7128], zoom: 11, class: "h-[420px]") %>
    # @example A blank globe for your own layers
    #   <%= mapcn_map(blank: true, projection: :globe, zoom: 1.5, class: "aspect-square") do %>
    #     <%# parts from the items built on this one %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :mapcn_map

      LIGHT_STYLE = "https://tiles.openfreemap.org/styles/positron"
      DARK_STYLE = "https://tiles.openfreemap.org/styles/dark"
      LIBRARY = "https://cdn.jsdelivr.net/npm/maplibre-gl@6.15.0/dist/maplibre-gl.mjs"
      STYLESHEET = "https://cdn.jsdelivr.net/npm/maplibre-gl@6.15.0/dist/maplibre-gl.css"
      THEMES = [ nil, :light, :dark ].freeze
      PROJECTIONS = [ nil, :mercator, :globe ].freeze

      AGENT_RULES = [
        "The map fills its box: give the root a height (class: \"h-96\" or an aspect ratio) or a parent with one.",
        "center: is [longitude, latitude]. styles: { light:, dark: } takes MapLibre style URLs or style hashes; " \
        "blank: true draws no basemap, for your own layers.",
        "Extra MapLibre options (minZoom, maxBounds, interactive, ...) go in options: with MapLibre's camelCase keys."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--mapcn-map" do
            register
            value :center, from: :center_value
            value :zoom
            value :bearing
            value :pitch
            value :theme, from: :theme_value
            value :light_style, from: :light_style
            value :dark_style, from: :dark_style
            value :blank
            value :projection, from: :projection_value
            value :options, from: :options_value
            value :loading
            value :library
            value :stylesheet, from: :stylesheet_value
          end
        end
        on :canvas do
          controller :"community--mapcn-map" do
            target :canvas
          end
        end
        on :loader do
          controller :"community--mapcn-map" do
            target :loader
          end
        end
        on :error do
          controller :"community--mapcn-map" do
            target :error
          end
        end
      end

      option :center, ActiveModel::Type::Value.new, default: [ 0, 0 ], doc: "[longitude, latitude] the map opens on."
      option :zoom, :float, default: 0.0, doc: "The zoom level the map opens at."
      option :bearing, :float, default: 0.0, doc: "Rotation in degrees."
      option :pitch, :float, default: 0.0, doc: "Tilt in degrees."
      option :theme, :symbol, doc: "light or dark; by default the .dark class on <html> (not the system preference)."
      option :styles, ActiveModel::Type::Value.new, default: {}, doc: "{ light:, dark: }, each a MapLibre style URL or style hash; OpenFreeMap by default."
      option :blank, :boolean, default: false, doc: "No basemap: a transparent canvas for your own layers (a tinted sphere on a globe). Ignored when styles: is given."
      option :projection, :symbol, doc: "mercator (the default) or globe."
      option :options, ActiveModel::Type::Value.new, default: {}, doc: "Further MapLibre MapOptions, with MapLibre's camelCase keys."
      option :loading, :boolean, default: false, doc: "Keeps the loader over the map, for data still on its way."
      option :label, :string, doc: "What the map shows, for a screen reader; \"Map\" by default."
      option :region, :boolean, default: true,
                                doc: "The root is a region named by label:. false leaves out the role and the name, for a host whose own box around the map is the labelled region."
      option :library, :string, default: LIBRARY, doc: "Where MapLibre GL's ES module is imported from: a URL, or a bare specifier the host's importmap pins (\"maplibre-gl\")."
      option :stylesheet, ActiveModel::Type::Value.new, default: STYLESHEET, doc: "MapLibre's stylesheet, linked once per page; false when the host links it itself."

      validates :theme, inclusion: { in: THEMES }
      validates :projection, inclusion: { in: PROJECTIONS }

      part "mapcn-map", "The root: a relative box the map fills; parts built on this item render inside it"
      part "mapcn-map-canvas", "The element MapLibre draws into, kept across a Turbo morph"
      part "mapcn-map-loader", "Three pulsing dots over the map until its style has loaded"
      part "mapcn-map-error", "The message shown when MapLibre or WebGL is unavailable"

      private

      def center_value = Array(center).map(&:to_f)
      def theme_value = theme.to_s
      def projection_value = projection.to_s
      def options_value = options.to_h
      def stylesheet_value = stylesheet.presence || ""

      def light_style = style_for(:light, LIGHT_STYLE)
      def dark_style = style_for(:dark, DARK_STYLE)

      # Styles a host gives win (a missing scheme falls back to OpenFreeMap);
      # blank: true without styles leaves both empty, and the controller draws
      # the transparent style.
      def style_for(scheme, fallback)
        given = styles.to_h.transform_keys(&:to_sym)
        style = if given.any? then given[scheme] || fallback
        elsif !blank then fallback
        end
        style.is_a?(Hash) ? style.to_json : style.to_s
      end

      def map_label = label.presence || t("community.mapcn_map.label", default: "Map")

      # The root's role and name; none when the host's own box is the region.
      def region_attributes = region ? { role: "region", "aria-label": map_label } : {}
    end
  end
end
