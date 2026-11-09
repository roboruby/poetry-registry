# frozen_string_literal: true

module Community
  module LucideAnimatedBatteryWarning
    # Lucide's battery-warning icon, animated: hovered, the exclamation mark fades and swells (opacity 1, 0.4, 1; scale 1, 1.1, 1) for as long as the hover lasts. The server
    # renders the icon at rest; the motion is CSS keyframes from this item's
    # stylesheet and holds still under reduced motion.
    #
    # Adapted from lucide-animated/battery-warning (MIT, Copyright (c) 2024-2026 pqoqubbw
    # pqoqubbw), https://github.com/pqoqubbw/icons. The original drives the
    # elements with motion/react variants.
    #
    # @example On its own hover
    #   <%= lucide_animated_battery_warning %>
    # @example Driven by the button around it
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_battery_warning(size: 20, trigger: :host) %> Low battery
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_battery_warning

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

      part "lucide-animated-battery-warning", "The inline root holding the icon"
        part "lucide-animated-battery-warning-mark", "The exclamation mark group: fades and swells"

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
