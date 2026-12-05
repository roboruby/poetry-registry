# frozen_string_literal: true

module Community
  module DiceuiColorSwatch
    # A small bordered square that shows one color, named for assistive
    # technology. A translucent color sits over a checkerboard so its alpha
    # reads; no color, or a value that is not a CSS color, renders an empty
    # swatch.
    #
    # Adapted from Dice UI's color-swatch (MIT, Copyright (c) 2024 Sadman
    # Sakib), https://github.com/sadmann7/diceui.
    #
    # @example A brand color
    #   <%= diceui_color_swatch(color: "oklch(0.62 0.19 260)") %>
    class Component < Poetry::Core::Component
      helper :diceui_color_swatch

      SIZES = %i[default sm lg].freeze
      # What the swatch accepts: a hex color, a color function, or a CSS
      # color keyword. The browser has the final say; anything else renders
      # an empty swatch rather than invalid CSS.
      COLOR = /\A(?:#\h{3,4}|#\h{6}|#\h{8}|(?:rgba?|hsla?|hwb|lab|lch|oklab|oklch|color)\([^();{}<>"]*\)|[a-z]+)\z/i
      # The colors that let what is behind them show through.
      ALPHA = [ /\A#(?:\h{4}|\h{8})\z/i, /\A(?:rgba|hsla)\(/i, %r{\([^)]*/\s*[\d.]+%?\s*\)\z}, /\Atransparent\z/i ].freeze

      AGENT_RULES = [
        "color: is any CSS color; a swatch with none is empty and named \"No color selected\".",
        "A swatch is an image of a color, named for screen readers; put the color's name or value in visible text beside it when it matters."
      ].freeze

      style :size, default: :default, required: true, variants: SIZES

      option :color, :string, doc: "The CSS color shown; none shows an empty swatch."
      option :disabled, :boolean, default: false, doc: "Dims the swatch and ignores the pointer."
      option :without_transparency, :boolean, default: false, doc: "Shows a translucent color flat, without the checkerboard."

      validates :size, inclusion: { in: SIZES }

      part "diceui-color-swatch", "The swatch itself, an image of the color",
           states: { "data-disabled" => { condition: "when disabled" }, "data-size" => { condition: "always", values: SIZES.map(&:to_s) } }

      # The root markup: an image named for its color, its size, and the
      # background that draws the color.
      def root_attributes
        super("role" => "img", "aria-label" => label, "aria-disabled" => (disabled || nil), "data-disabled" => (disabled ? "" : nil),
          "data-size" => size, "style" => background)
      end

      # The color, trimmed, or nil.
      # @api private
      def value = color.to_s.strip.presence

      # The accessible name.
      # @api private
      def label
        value ? t("community.diceui_color_swatch.label", color: value, default: "Color swatch: %{color}") : t("community.diceui_color_swatch.none", default: "No color selected")
      end

      # The inline background: empty for no color or one that is not a CSS
      # color (the original's slash for no color is drawn in a color its own
      # theme cannot resolve, so it shows nothing), a checkerboard under a
      # translucent one, the color itself otherwise. The checker's dark
      # squares are the foreground at 18% over the background: the
      # original's #ccc on white in the light scheme.
      # @api private
      def background
        return "background-color: transparent; forced-color-adjust: none" unless value&.match?(COLOR)
        return "background-color: #{value}; forced-color-adjust: none" if without_transparency || ALPHA.none? { value.match?(it) }

        "background: linear-gradient(#{value}, #{value}), repeating-conic-gradient(color-mix(in oklab, var(--foreground) 18%, var(--background)) 0% 25%, " \
          "var(--background) 0% 50%) 0% 50% / 10px 10px; forced-color-adjust: none"
      end

      private :value, :label, :background
    end
  end
end
