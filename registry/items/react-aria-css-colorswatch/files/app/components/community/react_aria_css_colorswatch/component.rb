# frozen_string_literal: true

module Community
  module ReactAriaCssColorswatch
    # A round swatch of one colour, drawn over a checkerboard so a
    # transparent colour reads as transparent. It is an image to assistive
    # technology, named by its label; with none it is named in words as the
    # original names it ("cyan blue", "dark vibrant magenta, 50%
    # transparent"), and a colour those words cannot read (oklch(), a named
    # colour) by its string.
    #
    # Adapted from React Aria's css-colorswatch (Apache-2.0, Copyright Adobe),
    # https://github.com/adobe/react-spectrum. The colour travels in a CSS
    # custom property; the checkerboard and ring come from theme tokens. The
    # naming (ColorName, color_name.rb) is adapted from the original's
    # packages/react-stately/src/color/Color.ts (getColorName, getOklchHue,
    # toOKLCH) and packages/react-aria/src/color/useColorSwatch.ts, with the
    # words of packages/react-stately/intl/color/en-US.json.
    #
    # @example A named swatch
    #   <%= react_aria_css_colorswatch(color: "#7c3aed", label: "Violet") %>
    class Component < Poetry::Core::Component
      helper :react_aria_css_colorswatch

      AGENT_RULES = [
        "color: is any CSS colour (hex, rgb(), hsl(), oklch(), a name); alpha shows the checkerboard through it.",
        "label: names the colour for screen readers; without it a hex, rgb(), hsl() or hsb() colour is named in words (\"cyan blue\")."
      ].freeze

      option :color, :string, default: "transparent", doc: "Any CSS colour; it is the swatch's data, not a theme default."
      option :label, :string, doc: "The accessible name; the colour in words when omitted (\"cyan blue\")."

      part "react-aria-css-colorswatch", "The round swatch, role img"

      private

      def accessible_name = label.presence || ColorName.for(color) || color
    end
  end
end
