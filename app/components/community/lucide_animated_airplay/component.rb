# frozen_string_literal: true

module Community
  module LucideAnimatedAirplay
    # Lucide's airplay icon: hovered, the screen outline draws itself in while the triangle
    # scales up from small with a slight overshoot and fades in. The server renders the icon
    # at rest; the motion is CSS keyframes from this item's stylesheet and holds still under
    # reduced motion.
    #
    # Adapted from lucide-animated/airplay (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons. The original drives the
    # paths with motion/react variants; the timing is CSS keyframes with the
    # same durations, delays and eases.
    #
    # @example On its own hover
    #   <%= lucide_animated_airplay %>
    # @example Driven by the button around it
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_airplay(size: 16, trigger: :host) %> Airplay
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_airplay

      TRIGGERS = %i[self host].freeze

      AGENT_RULES = [
        "A decorative icon: it is aria-hidden, so the link or button around it carries the words.",
        "trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host " \
        "element is hovered or focused; data-animate=\"true\" set by a script starts it."
      ].freeze

      option :size, :integer, default: 28, doc: "Width and height in pixels."
      option :stroke_width, :float, default: 2, doc: "The stroke width in the 24-unit viewBox."
      option :trigger, :symbol, default: :self,
                                doc: "What starts the animation: :self its own hover, :host the nearest " \
                                     "data-lucide-animated-host element's hover or focus."

      validates :trigger, inclusion: { in: TRIGGERS }

      part "lucide-animated-airplay", "The inline root holding the icon"
      part "lucide-animated-airplay-screen", "The screen outline: draws in"
      part "lucide-animated-airplay-triangle", "The triangle: scales up and fades in"

      # The stroke width as the SVG attribute: 2, not 2.0.
      def stroke_width_attribute
        width = stroke_width.to_f
        width == width.round ? width.round : width
      end

      # The root: which trigger starts the animation.
      def root_attributes
        super("data-trigger" => trigger)
      end
    end
  end
end
