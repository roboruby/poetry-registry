# frozen_string_literal: true

module Community
  module ReactAriaTailwindColorswatch
    # A rounded square swatch of one colour, drawn over a checkerboard so a
    # transparent colour reads as transparent. It is an image to assistive
    # technology, named by its label (the colour string when none is given).
    #
    # Adapted from React Aria's tailwind-colorswatch (Apache-2.0, Copyright Adobe),
    # https://github.com/adobe/react-spectrum. The colour travels in a CSS
    # custom property; the checkerboard and hairline come from theme tokens.
    #
    # @example A named swatch
    #   <%= react_aria_tailwind_colorswatch(color: "#7c3aed", label: "Violet") %>
    class Component < Poetry::Core::Component
      helper :react_aria_tailwind_colorswatch

      AGENT_RULES = [
        "color: is any CSS colour (hex, rgb(), hsl(), oklch(), a name); alpha shows the checkerboard through it.",
        "label: names the colour for screen readers; give a human name where you have one."
      ].freeze

      option :color, :string, default: "transparent", doc: "Any CSS colour; it is the swatch's data, not a theme default."
      option :label, :string, doc: "The accessible name; the colour string when omitted."

      part "react-aria-tailwind-colorswatch", "The rounded swatch, role img"

      private

      def accessible_name = label.presence || color
    end
  end
end
