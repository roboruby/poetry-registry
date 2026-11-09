# frozen_string_literal: true

module Community
  module ReactAriaTailwindColorthumb
    # The draggable handle of a colour slider, area or wheel: a circle filled
    # with the colour at its point, a ring in the background colour and a
    # hairline in the foreground on both sides of it. It grows while the input
    # inside it is focus-visible and greys out when disabled. It renders no position and takes no focus of its own: the
    # colour control that composes it places it and nests its focusable input
    # in the block.
    #
    # Adapted from React Aria's tailwind-colorthumb (Apache-2.0, Copyright
    # Adobe), https://github.com/adobe/react-spectrum. The colour travels in a
    # CSS custom property; every other colour is a theme token.
    #
    # @example A thumb a slider places at 30%
    #   <%= react_aria_tailwind_colorthumb(color: "hsl(108 100% 50%)", class: "absolute top-1/2 left-[30%] -translate-1/2") do %>
    #     <input type="range" class="sr-only" aria-label="Hue">
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :react_aria_tailwind_colorthumb

      AGENT_RULES = [
        "color: is any CSS colour: the value under the handle.",
        "The composing control positions the thumb and nests its focusable input in the block; do not pass style:, which replaces the colour."
      ].freeze

      option :color, :string, default: "transparent", doc: "Any CSS colour: the value at the thumb's point."
      option :disabled, :boolean, default: false, doc: "Greys the thumb out, as its control does when disabled."

      part "react-aria-tailwind-colorthumb", "The round handle; holds the control's input"

      private

      def thumb_attributes
        attrs = { "style" => "--react-aria-tailwind-colorthumb-color: #{color}" }
        attrs["data-disabled"] = "true" if disabled
        root_attributes(attrs)
      end
    end
  end
end
