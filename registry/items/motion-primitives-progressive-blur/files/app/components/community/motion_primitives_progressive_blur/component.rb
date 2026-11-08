# frozen_string_literal: true

module Community
  module MotionPrimitivesProgressiveBlur
    # A stack of backdrop-blur bands, each masked to a slice of one axis, so
    # content beneath blurs more and more toward the chosen edge. The bands
    # take no pointer events. Size and place it with class:.
    #
    # Adapted from motion-primitives/progressive-blur (MIT, Copyright (c) 2024
    # ibelick), https://github.com/ibelick/motion-primitives.
    #
    # @example A blur at the bottom of a scroller
    #   <%= motion_primitives_progressive_blur(class: "absolute inset-x-0 bottom-0 h-24") %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_progressive_blur

      ANGLES = { "top" => 0, "right" => 90, "bottom" => 180, "left" => 270 }.freeze

      AGENT_RULES = [
        "Position it over the content with class:, inside a relatively positioned container.",
        "The edge named by direction: is where the blur is strongest."
      ].freeze

      option :direction, :string, default: "bottom", doc: "Edge of strongest blur: top, right, bottom or left."
      option :blur_layers, :integer, default: 8, doc: "Number of blur bands."
      option :blur_intensity, :float, default: 0.25, doc: "Pixels of blur added per band."

      part "motion-primitives-progressive-blur", "The pointer-transparent wrapper"
      part "motion-primitives-progressive-blur-layer", "One masked backdrop-blur band"

      private

      def angle = ANGLES.fetch(direction.to_s, 180)

      def num(value) = value.to_f.round(4).to_s.sub(/\.0\z/, "")

      def layers
        count = [ blur_layers.to_i, 2 ].max
        segment = 1.0 / (blur_layers.to_i + 1)
        Array.new(count) do |index|
          stops = (0..3).map do |i|
            alpha = [ 1, 2 ].include?(i) ? 1 : 0
            "rgba(255, 255, 255, #{alpha}) #{num((index + i) * segment * 100)}%"
          end
          gradient = "linear-gradient(#{angle}deg, #{stops.join(', ')})"
          blur = "blur(#{num(index * blur_intensity.to_f)}px)"
          "mask-image: #{gradient}; -webkit-mask-image: #{gradient}; backdrop-filter: #{blur}; -webkit-backdrop-filter: #{blur};"
        end
      end
    end
  end
end
