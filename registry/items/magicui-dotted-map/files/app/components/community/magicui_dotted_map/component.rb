# frozen_string_literal: true

module Community
  module MagicuiDottedMap
    # A map of the world drawn as a grid of small dots, one wherever the
    # grid falls on land, with markers at the latitudes and longitudes you
    # give it. Alternate rows shift half a step (stagger:) for a honeycomb
    # look, and a marker can pulse with two rings spreading out of it. The
    # dots take the text color; the markers default to the theme's first
    # chart color. It renders on the server as one SVG: the land is sampled
    # in Ruby from the same outlines, projection and grid as the original,
    # and the pulse is a CSS keyframe that stops under reduced motion.
    # with_marker_overlay draws your own SVG over each marker (a flag, a
    # label), given where the marker landed, as the original's
    # renderMarkerOverlay does.
    #
    # Adapted from Magic UI's dotted-map (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui, and the svg-dotted-map
    # library it draws with (MIT, Copyright (c) 2025 Jesse Winton),
    # https://github.com/thejessewinton/svg-dotted-map.
    #
    # @example Offices, the head office pulsing
    #   <%= magicui_dotted_map(label: "Our offices", markers: [
    #         { lat: 40.71, lng: -74.01, pulse: true }, { lat: 51.51, lng: -0.13 }, { lat: 35.68, lng: 139.65 }
    #       ]) %>
    # @example A label beside each marker
    #   <%= magicui_dotted_map(markers: @offices.map { { lat: _1.lat, lng: _1.lng, size: 1, city: _1.city } }) do |map| %>
    #     <% map.with_marker_overlay do |marker| %>
    #       <%= content_tag(:text, marker[:city], x: marker[:x] + marker[:r] * 1.6, y: marker[:y], "font-size": 2) %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :magicui_dotted_map

      # svg-dotted-map's default region and the radius it pads the grid by.
      REGION = { lat: -56.0..71.0, lng: -179.0..179.0 }.freeze
      PADDING = 0.3 * 1.25
      EARTH = 20_037_508.34

      AGENT_RULES = [
        "markers: is an array of { lat:, lng: } hashes, each with an optional size: (the dot's radius in map units) and pulse: (true or false, overriding pulse:).",
        "The map is a picture: give it label: or name the places in text beside it; without label: it is hidden from screen readers.",
        "It fills its parent's width at the width:height aspect; the dots take the text color (text-* class), the markers marker_color:."
      ].freeze

      option :width, :integer, default: 150, doc: "The map's width in map units; with height: it sets the aspect."
      option :height, :integer, default: 75, doc: "The map's height in map units."
      option :map_samples, :integer, default: 5000, doc: "About how many grid points to sample, land and sea; more makes finer dots."
      option :markers, ActiveModel::Type::Value.new, default: [].freeze, doc: "Places to mark: an array of { lat:, lng:, size:, pulse: } hashes."
      option :dot_color, :string, default: "currentColor", doc: "Any CSS color for the land dots; the text color by default."
      option :marker_color, :string, default: "var(--chart-1)", doc: "Any CSS color for the markers and their rings."
      option :dot_radius, :float, default: 0.2, doc: "A dot's radius in map units, and a marker's when it has no size:."
      option :stagger, :boolean, default: true, doc: "Shifts every other row half a step, for a honeycomb grid."
      option :pulse, :boolean, default: false, doc: "Pulses every marker that does not say pulse: false."
      option :label, :string, doc: "What the map shows, for a screen reader; without it the map is aria-hidden."

      renders_one :marker_overlay,
                  doc: "SVG drawn over each marker, the original's renderMarkerOverlay: the block is called once " \
                       "per marker with a Hash of the marker's own keys (lat:, lng:, size:, pulse: and any of yours) " \
                       "and where it was drawn, x:, y: and r: in map units, and its index:.",
                  renders: lambda { |&block|
                    @marker_overlay = block
                    nil
                  }

      validates :width, :height, :map_samples, :dot_radius, numericality: { greater_than: 0 }

      part "magicui-dotted-map", "The svg, as wide as its parent at the map's aspect"
      part "magicui-dotted-map-dots", "The group of land dots, filled with dot_color"
      part "magicui-dotted-map-marker", "One marker: its dot and, when it pulses, its rings"
      part "magicui-dotted-map-overlay", "What with_marker_overlay draws for one marker, after it"
      part "magicui-dotted-map-ring", "A ring spreading out of a pulsing marker",
           vars: { "--magicui-dotted-map-r" => "the marker's radius, where the ring starts",
                   "--magicui-dotted-map-to" => "the radius the ring spreads to",
                   "--magicui-dotted-map-delay" => "when the ring starts" }

      def root_attributes
        a11y = label.present? ? { "role" => "img", "aria-label" => label } : { "aria-hidden" => "true" }
        super({ "viewBox" => "0 0 #{width} #{height}", "xmlns" => "http://www.w3.org/2000/svg" }.merge(a11y))
      end

      # The land outlines in longitude and latitude, where the library tests
      # its samples, each ring with its bounding box, worked out once per
      # process.
      def self.land
        @land ||= Land::POLYGONS.map do |rings|
          outer, *holes = rings.map { |ring| bounded_ring(ring) }
          { outer:, holes: }
        end
      end

      def self.bounded_ring(flat)
        coords = flat.each_slice(2).to_a
        xs = coords.map(&:first)
        ys = coords.map(&:last)
        { coords:, min_x: xs.min, max_x: xs.max, min_y: ys.min, max_y: ys.max }
      end

      # Web Mercator, as svg-dotted-map projects.
      def self.project(lng, lat)
        y = Math.log(Math.tan((90 + lat) * Math::PI / 360)) / (Math::PI / 180)
        [ lng * EARTH / 180, y * EARTH / 180 ]
      end

      # Back from projected metres to longitude and latitude, as the library
      # does before its land test.
      def self.unproject(x, y)
        [ x * 180 / EARTH, (Math.atan(Math.exp(y * Math::PI / EARTH)) * 360 / Math::PI) - 90 ]
      end

      def self.inside_ring?(x, y, ring)
        return false if x < ring[:min_x] || x > ring[:max_x] || y < ring[:min_y] || y > ring[:max_y]

        coords = ring[:coords]
        inside = false
        j = coords.size - 1
        coords.each_with_index do |(xi, yi), i|
          xj, yj = coords[j]
          inside = !inside if (yi > y) != (yj > y) && x < ((xj - xi) * (y - yi) / (yj - yi)) + xi
          j = i
        end
        inside
      end

      def self.land?(lng, lat)
        land.any? { |polygon| inside_ring?(lng, lat, polygon[:outer]) && polygon[:holes].none? { inside_ring?(lng, lat, it) } }
      end

      # The sampled grid for one size: its land points with the stagger
      # step and row order, cached per process like the library's cache.
      # Sampled as svg-dotted-map 2.0.1's getMapPoints does: a grid half as
      # fine again each way, each sample tested in longitude and latitude,
      # and each land hit snapped to the dot it falls nearest (keyed by the
      # dot's rounded position, so a dot two hits share is drawn once).
      def self.grid(width, height, samples)
        @grids ||= {}
        @grids[[ width, height, samples ]] ||= begin
          aspect = width.to_f / height
          rows = js_round(Math.sqrt(samples / aspect))
          columns = js_round(rows * aspect)
          x_min, y_min = project(REGION[:lng].min, REGION[:lat].min)
          x_max, y_max = project(REGION[:lng].max, REGION[:lat].max)
          x_range = x_max - x_min
          y_range = y_max - y_min
          span_x = width - (2 * PADDING)
          span_y = height - (2 * PADDING)
          sample_rows = [ rows, (rows * 1.5).ceil ].max
          sample_columns = [ columns, (columns * 1.5).ceil ].max
          hits = {}
          sample_rows.times do |row|
            sample_columns.times do |column|
              x = PADDING + (column.to_f / (sample_columns - 1) * span_x)
              y = PADDING + (row.to_f / (sample_rows - 1) * span_y)
              lng, lat = unproject((x / width * x_range) + x_min, y_max - (y / height * y_range))
              next unless land?(lng.clamp(-180, 180), lat.clamp(-85, 85))

              dot_x = PADDING + (js_round(column.to_f / sample_columns * (columns - 1)).to_f / (columns - 1) * span_x)
              dot_y = PADDING + (js_round(row.to_f / sample_rows * (rows - 1)).to_f / (rows - 1) * span_y)
              hits["#{js_round(dot_x)};#{js_round(dot_y)}"] = [ dot_x, dot_y ]
            end
          end
          points = hits.values
          row_index = {}
          step = 0
          points.sort_by { |x, y| [ y, x ] }.chunk_while { |a, b| a[1] == b[1] }.each do |row|
            row_index[row.first[1]] ||= row_index.size
            row.each_cons(2) do |(a, _), (b, _)|
              delta = b - a
              step = step.zero? ? delta : [ step, delta ].min if delta.positive?
            end
          end
          { points:, row_index:, step: step.zero? ? 1 : step, rows:, columns:, x_min:, y_max:, x_range:, y_range:, span_x:, span_y: }.freeze
        end
      end

      # JavaScript's Math.round: halves round up.
      def self.js_round(value) = (value + 0.5).floor

      private

      def grid = @grid ||= self.class.grid(width, height, map_samples)

      def offset(y)
        stagger && grid[:row_index].fetch(y, 0).odd? ? grid[:step] / 2 : 0
      end

      # Each land dot, staggered.
      def dots = grid[:points].map { |x, y| [ x + offset(y), y ] }

      # Each marker snapped to the grid point nearest it, as the library
      # places it, with its radius, whether it pulses, and the marker as
      # given with its place and index, for the overlay.
      def placed_markers
        Array(markers).each_with_index.map do |marker, index|
          marker = marker.to_h.symbolize_keys
          px, py = self.class.project(marker[:lng].to_f, marker[:lat].to_f)
          column = self.class.js_round((px - grid[:x_min]) / grid[:x_range] * (grid[:columns] - 1))
          row = self.class.js_round((grid[:y_max] - py) / grid[:y_range] * (grid[:rows] - 1))
          y = PADDING + (row.to_f / (grid[:rows] - 1) * grid[:span_y])
          x = PADDING + (column.to_f / (grid[:columns] - 1) * grid[:span_x]) + offset(y)
          r = (marker[:size] || dot_radius).to_f
          pulses = pulse ? marker[:pulse] != false : marker[:pulse] == true
          { x:, y:, r:, pulses:, overlay: marker.merge(x:, y:, r:, index:) }
        end
      end

      def dots_attributes = element_attributes(:dots, { "style" => "fill: #{dot_color}" })

      def marker_attributes = element_attributes(:marker, { "style" => "fill: #{marker_color}; stroke: #{marker_color}" })

      # The two rings, the second half a beat behind and a touch fainter.
      def ring_attributes(marker, second)
        element_attributes(:ring, {
          "cx" => number(marker[:x]), "cy" => number(marker[:y]), "r" => number(marker[:r]), "fill" => "none",
          "stroke-width" => second ? "0.3" : "0.35", "stroke-opacity" => second ? "0.9" : "1",
          "style" => "--magicui-dotted-map-r: #{number(marker[:r])}px; --magicui-dotted-map-to: #{number(marker[:r] * 2.8)}px; " \
                     "--magicui-dotted-map-delay: #{second ? "0.7s" : "0s"}"
        })
      end

      # What the overlay block draws for one marker, in a group of its
      # own after the marker's, so it takes none of the marker's fill.
      def overlay(marker)
        marker_overlay? # the content block sets the slot
        return if @marker_overlay.nil?

        element_tag(:g, @marker_overlay.call(marker[:overlay]), **element_attributes(:overlay))
      end

      def number(value) = format("%g", value.to_f.round(3))
    end
  end
end
