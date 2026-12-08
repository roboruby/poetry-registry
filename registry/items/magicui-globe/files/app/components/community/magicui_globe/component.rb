# frozen_string_literal: true

module Community
  module MagicuiGlobe
    # An autorotating dotted globe drawn with WebGL, with markers sized by
    # how much happens at each place. It fills its positioned parent as a
    # square up to 600px, fades in once drawn, turns slowly while on screen,
    # and drags sideways with a spring; the arrow keys turn it too. Under
    # reduced motion it stands still and dragging still works. The globe is
    # a picture: say what it shows with label: or in text beside it. Under a
    # .dark ancestor it draws the dark globe; config:, the original's config
    # prop, sets any of the kernel's own options, colours included, which
    # then hold in both schemes.
    #
    # Adapted from Magic UI's globe (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example Behind a heading, in a relative box
    #   <div class="relative h-96 overflow-hidden">
    #     <%= magicui_globe(label: "Where our customers are", class: "top-28") %>
    #   </div>
    # @example The original's white globe, whatever the scheme
    #   <%= magicui_globe(label: "Our cities", config: { dark: 0, baseColor: [ 1, 1, 1 ], glowColor: [ 1, 1, 1 ] }) %>
    class Component < Poetry::Core::Component
      helper :magicui_globe

      # The original's cities: [latitude, longitude] and a dot size.
      MARKERS = [
        { location: [ 14.5995, 120.9842 ], size: 0.03 },
        { location: [ 19.076, 72.8777 ], size: 0.1 },
        { location: [ 23.8103, 90.4125 ], size: 0.05 },
        { location: [ 30.0444, 31.2357 ], size: 0.07 },
        { location: [ 39.9042, 116.4074 ], size: 0.08 },
        { location: [ -23.5505, -46.6333 ], size: 0.1 },
        { location: [ 19.4326, -99.1332 ], size: 0.1 },
        { location: [ 40.7128, -74.006 ], size: 0.1 },
        { location: [ 34.6937, 135.5022 ], size: 0.05 },
        { location: [ 41.0082, 28.9784 ], size: 0.06 }
      ].freeze

      AGENT_RULES = [
        "The globe is absolutely positioned: put it in a relative parent with a height, and move it with class: (top-28).",
        "markers: is [{ location: [latitude, longitude], size: 0.01..0.2 }]. The globe is a picture: give it label: " \
        "or name the places in text beside it."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--magicui-globe" do
            register
            value :markers, from: :markers_json
            value :config, from: :config_json
          end
        end
        on :canvas do
          controller :"community--magicui-globe" do
            target :canvas
            action :grab, on: :pointerdown
            action :release, on: :pointerup
            action :release, on: :pointerout
            action :release, on: :pointercancel
            action :move, on: :pointermove
            action :turn, on: :keydown
          end
        end
      end

      option :markers, ActiveModel::Type::Value.new, default: MARKERS, doc: "[{ location: [latitude, longitude], size: }, ...]"
      option :marker_color, :string, default: "var(--chart-1)", doc: "Any CSS colour for the markers."
      option :label, :string, default: "A turning globe", doc: "What the globe shows, for a screen reader."
      option :config, ActiveModel::Type::Value.new, default: {}.freeze,
                                                    doc: "The original's config: the globe kernel's options, by its own names " \
                                                         "(theta:, dark:, diffuse:, mapSamples:, mapBrightness:, baseColor:, " \
                                                         "markerColor:, glowColor:, markers:, scale:, offset:, opacity:), " \
                                                         "over the port's own; a colour given here holds in both schemes."

      part "magicui-globe", "The square the globe fills, absolutely positioned in its parent"
      part "magicui-globe-canvas", "The canvas the globe is drawn on; it drags and takes the arrow keys"

      def before_render
        raise ArgumentError, "magicui_globe config: takes a Hash of the globe's options" unless config.is_a?(Hash)

        bad = Array(markers).reject { |marker| valid_marker?(marker) }
        return if bad.empty?

        raise ArgumentError, "magicui_globe markers: takes [{ location: [lat, lng], size: }] (got #{bad.first.inspect})"
      end

      def call
        tag.div(**root_attributes) do
          tag.canvas(**canvas_attributes)
        end
      end

      private

      def canvas_attributes
        stimulus_attributes_for(:canvas).merge(
          "data-slot" => "magicui-globe-canvas", class: css(:canvas), style: "color: #{marker_color}",
          tabindex: 0, role: "img", "aria-label" => label
        )
      end

      def valid_marker?(marker)
        marker = marker.to_h.symbolize_keys
        location = marker[:location]
        location.is_a?(Array) && location.size == 2 && location.all?(Numeric) && marker[:size].is_a?(Numeric)
      rescue NoMethodError, TypeError
        false
      end

      # The config as the kernel names its options. width:, height: and
      # onRender: are the controller's, as they are the original's: it
      # sizes the globe to its canvas and turns it every frame.
      def config_json
        config.to_h.transform_keys { |key| key.to_s.camelize(:lower) }.except("width", "height", "onRender").to_json
      end

      def markers_json
        Array(markers).map { |marker| marker.to_h.symbolize_keys.slice(:location, :size) }.to_json
      end
    end
  end
end
