# frozen_string_literal: true

module Community
  module LucideAnimatedBatteryFull
    # Lucide's battery-full icon whose three charge bars fade out and refill one after another while hovered. The server renders the icon at rest; the
    # motion is CSS keyframes from this item's stylesheet and holds still
    # under reduced motion.
    #
    # Adapted from lucide-animated/battery-full (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons. The original drives the
    # shapes with motion/react variants; here they are CSS keyframes.
    #
    # @example On its own hover
    #   <%= lucide_animated_battery_full %>
    # @example Driven by the button around it
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_battery_full(size: 20, trigger: :host) %> Fully charged
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_battery_full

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

      part "lucide-animated-battery-full", "The inline root holding the icon"
      part "lucide-animated-battery-full-line-0", "Charge bar 1: fades out, then back in after a 0.0s delay"
      part "lucide-animated-battery-full-line-1", "Charge bar 2: fades out, then back in after a 0.4s delay"
      part "lucide-animated-battery-full-line-2", "Charge bar 3: fades out, then back in after a 0.8s delay"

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
