# frozen_string_literal: true

module Community
  module ReactAriaCssColorthumb
    # The draggable handle of a colour slider, area or wheel: a circle
    # filled with the colour at its point, a ring in the background colour
    # and a hairline in the foreground on both sides of it, so it reads over
    # any colour. It grows while the input inside it is focus-visible and
    # greys out when disabled. It renders no position and takes no focus of
    # its own: the colour control that composes it places it and puts its
    # focusable input inside it as the block.
    #
    # Adapted from React Aria's css-colorthumb (Apache-2.0, Copyright Adobe),
    # https://github.com/adobe/react-spectrum. The colour travels in a CSS
    # custom property; the ring and hairline come from theme tokens.
    #
    # @example A thumb a slider places at 30%
    #   <%= react_aria_css_colorthumb(color: "hsl(108 100% 50%)", class: "absolute top-1/2 left-[30%] -translate-1/2") do %>
    #     <input type="range" class="sr-only" aria-label="Hue">
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :react_aria_css_colorthumb

      AGENT_RULES = [
        "color: is any CSS colour (hex, rgb(), hsl(), oklch(), a name): the value under the handle, the thumb's data.",
        "The composing control positions the thumb with classes and nests its focusable input in the block; do not pass style:, which replaces the colour."
      ].freeze

      option :color, :string, default: "transparent", doc: "Any CSS colour: the value at the thumb's point."
      option :disabled, :boolean, default: false, doc: "Greys the thumb out, as its control does when disabled."

      part "react-aria-css-colorthumb", "The round handle; holds the control's input"

      private

      def thumb_attributes
        attrs = { "style" => "--react-aria-css-colorthumb-color: #{color}" }
        attrs["data-disabled"] = "true" if disabled
        root_attributes(attrs)
      end
    end
  end
end
