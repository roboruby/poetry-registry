# frozen_string_literal: true

module Community
  module ReactAriaTailwindColorarea
    # The Tailwind colour area: the react-aria-css-colorarea component (its
    # colour parsing, range inputs, painting and Stimulus controller) in the
    # Tailwind frame, with the react-aria-tailwind-colorthumb handle. Press
    # or drag anywhere on the square to move the thumb; arrows step 1, Shift
    # with an arrow, Page Up/Down and Home/End step 10. Disabled, the square
    # drops its gradient for a flat neutral fill.
    #
    # Adapted from React Aria's tailwind-colorarea (Apache-2.0, Copyright
    # Adobe), https://github.com/adobe/react-spectrum. It subclasses the
    # merged css port rather than copying it; only the frame and the thumb
    # differ.
    #
    # @example A saturation and brightness area for the brand colour
    #   <%= react_aria_tailwind_colorarea(value: brand.color, x_name: "saturation", y_name: "brightness") %>
    class Component < Community::ReactAriaCssColorarea::Component
      helper :react_aria_tailwind_colorarea

      AGENT_RULES = [
        "value: is the colour, as #rgb, #rrggbb, rgb(), hsl() or hsb(); there is no default colour.",
        "It runs the community--react-aria-css-colorarea controller: listen for community--react-aria-css-colorarea:change and :change-end."
      ].freeze

      part "react-aria-tailwind-colorarea", "The square the colour is painted on"

      private

      # The tailwind thumb reads its own custom property; the shared
      # controller repaints --react-aria-css-colorthumb-color on the thumb,
      # so the fill reads that first and falls back to the server's colour.
      def thumb_color = "var(--react-aria-css-colorthumb-color, #{hex})"
    end
  end
end
