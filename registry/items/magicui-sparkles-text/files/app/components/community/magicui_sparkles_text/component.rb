# frozen_string_literal: true

module Community
  module MagicuiSparklesText
    # Bold text with small four-point stars that grow, turn and fade
    # around it. The first stars are drawn on the server (a seeded layout,
    # so the page reads the same on every load) and twinkle with a CSS
    # animation; a small controller then gives each star a life of 5 to 15
    # seconds and draws a new one in its place, as the original does, unless
    # the visitor asks for reduced motion. The text stays real text and the
    # stars are hidden from assistive technology.
    #
    # Adapted from Magic UI's sparkles-text (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The original's purple and
    # pink become the theme's chart ramp; both colors take any CSS color.
    #
    # @example A highlighted heading
    #   <%= magicui_sparkles_text(sparkles_count: 12) { "Poetry" } %>
    class Component < Poetry::Core::Component
      helper :magicui_sparkles_text

      PATH = "M9.82531 0.843845C10.0553 0.215178 10.9446 0.215178 11.1746 0.843845L11.8618 2.72026C12.4006 4.19229 12.3916 6.39157 13.5 7.5C14.6084 8.60843 16.8077 8.59935 18.2797 9.13822L20.1561 9.82534C20.7858 10.0553 20.7858 10.9447 20.1561 11.1747L18.2797 11.8618C16.8077 12.4007 14.6084 12.3916 13.5 13.5C12.3916 14.6084 12.4006 16.8077 11.8618 18.2798L11.1746 20.1562C10.9446 20.7858 10.0553 20.7858 9.82531 20.1562L9.13819 18.2798C8.59932 16.8077 8.60843 14.6084 7.5 13.5C6.39157 12.3916 4.19225 12.4007 2.72023 11.8618L0.843814 11.1747C0.215148 10.9447 0.215148 10.0553 0.843814 9.82534L2.72023 9.13822C4.19225 8.59935 6.39157 8.60843 7.5 7.5C8.60843 6.39157 8.59932 4.19229 9.13819 2.72026L9.82531 0.843845Z"

      AGENT_RULES = [
        "Wrap a short heading or phrase; the size comes from class: (text-6xl by default).",
        "color_first: and color_second: take any CSS color and default to the theme's chart-1 and chart-4. seed: picks " \
        "the first star layout; the stars then move on their own."
      ].freeze

      option :sparkles_count, :integer, default: 10, doc: "How many stars twinkle around the text."
      option :color_first, :string, default: "var(--chart-1)", doc: "One of the two star colors, any CSS color."
      option :color_second, :string, default: "var(--chart-4)", doc: "The other star color, any CSS color."
      option :seed, :integer, default: 7, doc: "Picks the first star layout; the same seed always draws the same first stars."

      use_stimulus do
        on :root do
          controller :"community--magicui-sparkles-text" do
            register
            value :first, from: :color_first
            value :second, from: :color_second
          end
        end
        on(:star) { controller(:"community--magicui-sparkles-text") { target :star } }
      end

      part "magicui-sparkles-text", "The text block"
      part "magicui-sparkles-text-star", "One twinkling star; the controller moves it when its life is over"

      # One star's svg: its place, colour, wait and size, and the
      # controller's target.
      # @api private
      def star_attributes(star)
        element_attributes(:star, { "style" => star[:style], "width" => "21", "height" => "21",
                                    "viewBox" => "0 0 21 21", "aria-hidden" => "true" })
      end

      private

      # Position, color, delay and size for each star, as the original's
      # random draw, made once per render from the seed.
      def sparkles
        rng = Random.new(seed)
        Array.new([ sparkles_count.to_i, 0 ].max) do
          {
            style: format(
              "left: %.2f%%; top: %.2f%%; color: %s; animation-delay: %.2fs; --sparkle-scale: %.2f",
              rng.rand * 100, rng.rand * 100, rng.rand > 0.5 ? color_first : color_second, rng.rand * 2, rng.rand + 0.3
            )
          }
        end
      end
    end
  end
end
