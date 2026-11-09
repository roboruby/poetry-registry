# frozen_string_literal: true

module Community
  module ReactAriaTailwindColorslider
    # The Tailwind colour slider: the react-aria-css-colorslider component
    # (its colour parsing, hidden range input, track gradient and Stimulus
    # controller) in the Tailwind frame. A 14rem grid holds the label and the
    # muted value over a 1.5rem rounded-md track painted with the channel's
    # range over a checkerboard, carrying the ringed
    # react-aria-tailwind-colorthumb. Vertical, the label sits over a 200px
    # track and the value hides. Disabled, the track drops its gradient for a
    # flat neutral fill and the thumb greys out.
    #
    # Adapted from React Aria's tailwind-colorslider (Apache-2.0, Copyright
    # Adobe), https://github.com/adobe/react-spectrum. It subclasses the
    # merged css port rather than copying it; the label wears the
    # react-aria-tailwind-field restyle.
    #
    # @example A hue slider
    #   <%= react_aria_tailwind_colorslider(value: "hsl(0, 100%, 50%)", channel: :hue, label: "Hue", name: "hue") %>
    class Component < Community::ReactAriaCssColorslider::Component
      helper :react_aria_tailwind_colorslider

      AGENT_RULES = [
        "value: is the colour, as #rgb, #rgba, #rrggbb, #rrggbbaa, rgb(), hsl() or hsb(); there is no default colour.",
        "It runs the community--react-aria-css-colorslider controller: listen for community--react-aria-css-colorslider:change and :change-end."
      ].freeze

      part "react-aria-tailwind-colorslider", "The slider root: label, value and track"

      private

      # The tailwind thumb reads its own custom property; the shared
      # controller repaints --react-aria-css-colorthumb-color on the thumb,
      # so the fill reads that first and falls back to the server's colour.
      def tailwind_thumb_color = "var(--react-aria-css-colorthumb-color, #{thumb_color})"
    end
  end
end
