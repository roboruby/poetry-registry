# frozen_string_literal: true

module Community
  module MagicuiDotPattern
    # A background of dots on a regular grid, drawn as an SVG pattern over
    # its positioned parent. Decoration only, aria-hidden and out of pointer
    # events; the dots take the text color. Static, the server renders the
    # whole pattern and it fills any box. With glow, a small Stimulus
    # controller measures the box and draws one dot per cell, each pulsing
    # on its own random timing through a CSS keyframe that stops under
    # reduced motion.
    #
    # Adapted from Magic UI's dot-pattern (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The original measures its
    # box and renders every dot as a motion circle; an SVG pattern does the
    # static case on the server and the controller does the glowing one.
    #
    # @example Behind a section, faded toward the edges
    #   <div class="relative h-96 overflow-hidden rounded-lg border">
    #     <%= magicui_dot_pattern(class: "[mask-image:radial-gradient(300px_circle_at_center,white,transparent)]") %>
    #   </div>
    class Component < Poetry::Core::Component
      helper :magicui_dot_pattern

      AGENT_RULES = [
        "Decoration: place it inside a relative, overflow-hidden element; it fills that box behind the content, which needs relative or z-10 to sit above it.",
        "Shape it with class: (a mask-image fade, opacity); the dots take the text color."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--magicui-dot-pattern" do
            register
            value :width
            value :height
            value :x
            value :y
            value :cx
            value :cy
            value :cr
            value :glow
          end
        end
        on :dots do
          controller :"community--magicui-dot-pattern" do
            target :dots
          end
        end
        on :field do
          controller :"community--magicui-dot-pattern" do
            target :field
          end
        end
      end

      option :width, :float, default: 16, doc: "The horizontal spacing between dots, in pixels."
      option :height, :float, default: 16, doc: "The vertical spacing between dots, in pixels."
      option :x, :float, default: 0, doc: "The pattern's horizontal offset, in pixels."
      option :y, :float, default: 0, doc: "The pattern's vertical offset, in pixels."
      option :cx, :float, default: 1, doc: "A dot's horizontal offset inside its cell, in pixels."
      option :cy, :float, default: 1, doc: "A dot's vertical offset inside its cell, in pixels."
      option :cr, :float, default: 1, doc: "A dot's radius, in pixels."
      option :glow, :boolean, default: false, doc: "Whether each dot glows and pulses on its own timing."

      validates :width, :height, numericality: { greater_than: 0 }
      validates :cr, numericality: { greater_than_or_equal_to: 0 }

      part "magicui-dot-pattern", "The aria-hidden svg filling its positioned parent"
      part "magicui-dot-pattern-field", "The rect painted with the dot pattern; the glowing dots take its place"
      part "magicui-dot-pattern-dots", "The layer the controller draws the glowing dots in"
      part "magicui-dot-pattern-dot", "One glowing dot, pulsing",
           vars: { "--magicui-dot-pattern-delay" => "its start, random up to 5 seconds",
                   "--magicui-dot-pattern-duration" => "one pulse's length, random 2 to 5 seconds" }

      # The root: decoration, hidden from assistive technology.
      def root_attributes
        super("aria-hidden" => "true")
      end

      private

      def base_id = @base_id ||= poetry_instance_id("magicui-dot-pattern")

      def gradient_id = "#{base_id}-gradient"

      def pattern_id = "#{base_id}-dots"

      def pattern_attributes
        { "id" => pattern_id, "width" => number(width), "height" => number(height),
          "patternUnits" => "userSpaceOnUse", "x" => number(x), "y" => number(y) }
      end

      def field_attributes
        element_attributes(:field, { "width" => "100%", "height" => "100%", "fill" => "url(##{pattern_id})" })
      end

      def dots_attributes
        element_attributes(:dots, { "fill" => "url(##{gradient_id})" })
      end

      def number(value) = format("%g", value.to_f.round(4))
    end
  end
end
