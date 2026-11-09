# frozen_string_literal: true

module Community
  module LucideAnimatedTruck
    # Lucide's truck icon, animated: hovered, the truck bobs, both wheels turn and three speed lines stream out behind it, for as long as the hover lasts. The server renders the icon at rest; the motion is CSS
    # keyframes from this item's stylesheet and holds still under reduced
    # motion.
    #
    # Adapted from lucide-animated/truck (MIT, Copyright (c) 2024-2026 pqoqubbw),
    # https://github.com/pqoqubbw/icons. The original drives the SVG with
    # motion/react variants; the motion here is CSS keyframes with the same
    # end pose and timing.
    #
    # @example On its own hover
    #   <%= lucide_animated_truck %>
    # @example Driven by the button around it
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_truck(size: 20, trigger: :host) %> Track shipment
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_truck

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

      part "lucide-animated-truck", "The inline root holding the icon"
      part "lucide-animated-truck-speed-1", "Top speed line: hidden at rest, streams backwards while animating"
      part "lucide-animated-truck-speed-2", "Middle speed line: streams backwards, a beat later"
      part "lucide-animated-truck-speed-3", "Bottom speed line: streams backwards, a beat later still"
      part "lucide-animated-truck-body", "The cab and cargo box: bobs"
      part "lucide-animated-truck-wheel-1-carrier", "The rear wheel's wrapper: bobs with the body"
      part "lucide-animated-truck-wheel-1", "The rear wheel: turns about its own centre"
      part "lucide-animated-truck-wheel-2-carrier", "The front wheel's wrapper: bobs with the body"
      part "lucide-animated-truck-wheel-2", "The front wheel: turns about its own centre"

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
