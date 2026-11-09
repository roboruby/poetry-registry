# frozen_string_literal: true

module Community
  module LucideAnimatedCupSoda
    # Lucide's cup-soda icon: hovered, the liquid wave sways, the straw bobs, and five bubbles rise and fade, for as long as the hover lasts.
    # The server renders the icon at rest; the motion is CSS keyframes from
    # this item's stylesheet and holds still under reduced motion.
    #
    # Adapted from lucide-animated/cup-soda (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons. The original drives the
    # paths with motion/react variants.
    #
    # @example On its own hover
    #   <%= lucide_animated_cup_soda %>
    # @example Driven by the button around it
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_cup_soda(size: 20, trigger: :host) %> Order drink
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_cup_soda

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

    part "lucide-animated-cup-soda", "The inline root holding the icon"
    part "lucide-animated-cup-soda-wave", "The liquid wave: sways up and down, forever"
    part "lucide-animated-cup-soda-straw", "The straw: bobs and stretches once"
    part "lucide-animated-cup-soda-bubble-1", "A bubble: rises, shrinks and fades, hidden at rest"
    part "lucide-animated-cup-soda-bubble-2", "A bubble: rises, shrinks and fades, hidden at rest"
    part "lucide-animated-cup-soda-bubble-3", "A bubble: rises, shrinks and fades, hidden at rest"
    part "lucide-animated-cup-soda-bubble-4", "A bubble: rises, shrinks and fades, hidden at rest"
    part "lucide-animated-cup-soda-bubble-5", "A bubble: rises, shrinks and fades, hidden at rest"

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
