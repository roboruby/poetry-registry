# frozen_string_literal: true

module Community
  module MagicuiAnimatedGridPattern
    # A grid of thin lines, drawn as an SVG pattern over its positioned
    # parent, whose squares light up a cell at a time: each fades in,
    # stays lit, fades out and moves to another random cell. Decoration
    # only, aria-hidden and out of pointer events. The server renders the
    # grid and the squares; the fades are CSS keyframes, which stop under
    # reduced motion and leave the squares lit. A small Stimulus controller
    # spreads the squares over the box it measures and moves each one when
    # it has faded out.
    #
    # Adapted from Magic UI's animated-grid-pattern (MIT, Copyright (c)
    # Magic UI), https://github.com/magicuidesign/magicui. The original
    # fades each square with motion and re-keys it to move it; keyframes
    # and a controller do the same here.
    #
    # @example Behind a section, skewed and faded toward the edges
    #   <div class="relative h-[500px] overflow-hidden rounded-lg border">
    #     <%= magicui_animated_grid_pattern(num_squares: 30, max_opacity: 0.1, duration: 3, repeat_delay: 1,
    #           class: "[mask-image:radial-gradient(500px_circle_at_center,white,transparent)] inset-y-[-30%] h-[200%] skew-y-12") %>
    #   </div>
    class Component < Poetry::Core::Component
      helper :magicui_animated_grid_pattern

      # The box the server spreads the squares over, in pixels, until the
      # controller measures the real one.
      SERVER_BOX = { width: 1280, height: 720 }.freeze

      AGENT_RULES = [
        "Decoration: place it inside a relative, overflow-hidden element; it fills that box behind the content, which needs relative or z-10 to sit above it.",
        "Shape it with class: (a mask-image fade, a skew, inset and height); the lines take stroke-* and the squares take the text color."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--magicui-animated-grid-pattern" do
            register
            value :width
            value :height
          end
        end
        on :square do
          controller :"community--magicui-animated-grid-pattern" do
            target :square
          end
        end
      end

      option :width, :float, default: 40, doc: "A grid cell's width, in pixels."
      option :height, :float, default: 40, doc: "A grid cell's height, in pixels."
      option :x, :float, default: -1, doc: "The grid's horizontal offset, in pixels."
      option :y, :float, default: -1, doc: "The grid's vertical offset, in pixels."
      option :stroke_dasharray, :float, default: 0, doc: "The dash and gap length of the grid lines; 0 draws them solid."
      option :num_squares, :integer, default: 50, doc: "How many squares light up."
      option :max_opacity, :float, default: 0.5, doc: "How far a square fades in, from 0 to 1."
      option :duration, :float, default: 4, doc: "Seconds a square takes to fade in, and again to fade out."
      option :repeat_delay, :float, default: 0.5, doc: "Seconds a square stays lit between its fades."

      validates :width, :height, :duration, numericality: { greater_than: 0 }
      validates :num_squares, :repeat_delay, :stroke_dasharray, numericality: { greater_than_or_equal_to: 0 }
      validates :max_opacity, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }

      part "magicui-animated-grid-pattern", "The aria-hidden svg filling its positioned parent: the grid and the squares"
      part "magicui-animated-grid-pattern-squares", "The layer the squares sit in, offset with the grid",
           vars: { "--magicui-animated-grid-pattern-duration" => "one fade's length",
                   "--magicui-animated-grid-pattern-repeat-delay" => "how long a square stays lit",
                   "--magicui-animated-grid-pattern-max-opacity" => "a lit square's opacity" }
      part "magicui-animated-grid-pattern-square", "One square: it fades in, stays lit, fades out and moves",
           vars: { "--magicui-animated-grid-pattern-delay" => "its start, a tenth of a second after the square before" }

      # The root: decoration, hidden from assistive technology.
      def root_attributes
        super("aria-hidden" => "true")
      end

      private

      def pattern_id
        @pattern_id ||= "#{poetry_instance_id("magicui-animated-grid-pattern")}-grid"
      end

      def pattern_attributes
        { "id" => pattern_id, "width" => number(width), "height" => number(height),
          "patternUnits" => "userSpaceOnUse", "x" => number(x), "y" => number(y) }
      end

      # One cell's top and left edges; the pattern repeats it.
      def line_path = "M.5 #{number(height)}V.5H#{number(width)}"

      def squares_attributes
        element_attributes(:squares, { "x" => number(x), "y" => number(y), "style" => squares_style })
      end

      # The fades' timing, read by the item's stylesheet.
      def squares_style
        "--magicui-animated-grid-pattern-duration: #{number(duration)}s; " \
          "--magicui-animated-grid-pattern-repeat-delay: #{number(repeat_delay)}s; " \
          "--magicui-animated-grid-pattern-max-opacity: #{number(max_opacity)}"
      end

      def square_attributes(index, (column, row))
        element_attributes(:square, { "width" => number(width - 1), "height" => number(height - 1),
                                      "x" => number((column * width) + 1), "y" => number((row * height) + 1),
                                      "fill" => "currentColor", "stroke-width" => "0",
                                      "style" => "--magicui-animated-grid-pattern-delay: #{number(index * 0.1)}s" })
      end

      # Each square's column and row before the controller measures the
      # box: spread over SERVER_BOX, the same on every render of this id.
      def cells
        random = Random.new(pattern_id.sum)
        columns = [ (SERVER_BOX[:width] / width).floor, 1 ].max
        rows = [ (SERVER_BOX[:height] / height).floor, 1 ].max
        Array.new(num_squares) { [ random.rand(columns), random.rand(rows) ] }
      end

      def number(value) = format("%g", value.to_f.round(4))
    end
  end
end
