# frozen_string_literal: true

module Community
  module LucideAnimatedClock
    # Lucide's clock icon whose hands sweep round the dial while hovered. The server renders the icon at rest; hovered, hour hand 0 to 360deg in 0.6s cubic-bezier(0.4, 0, 0.2, 1); minute hand 0 to 45deg in 0.5s easeInOut; both held.
    # The motion is CSS keyframes from this item's stylesheet and holds still
    # under reduced motion.
    #
    # Adapted from lucide-animated/clock (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons. The original drives the
    # icon with motion/react variants; here they are CSS keyframes and any
    # spring is a linear() easing computed from the same stiffness and damping.
    #
    # @example On its own hover
    #   <%= lucide_animated_clock %>
    # @example Driven by the button around it
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_clock(size: 20, trigger: :host) %> Show time
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_clock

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

          part "lucide-animated-clock", "The inline root holding the icon"
          part "lucide-animated-clock-hour", "The hour hand: sweeps a full turn and holds"
          part "lucide-animated-clock-minute", "The minute hand: swings 45 degrees and holds"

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
