# frozen_string_literal: true

module Community
  module LucideAnimatedTornado
    # Lucide's tornado icon, animated: hovered, the five bars each shake out and back twice, a tenth of a second apart from top to bottom, then come to rest. The server renders the icon at rest; the motion is CSS
    # keyframes from this item's stylesheet and holds still under reduced
    # motion.
    #
    # Adapted from lucide-animated/tornado (MIT, Copyright (c) 2024-2026 pqoqubbw),
    # https://github.com/pqoqubbw/icons. The original drives the SVG with
    # motion/react variants; the motion here is CSS keyframes with the same
    # end pose and timing.
    #
    # @example On its own hover
    #   <%= lucide_animated_tornado %>
    # @example Driven by the button around it
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_tornado(size: 20, trigger: :host) %> Storm alerts
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_tornado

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

      part "lucide-animated-tornado", "The inline root holding the icon"
      part "lucide-animated-tornado-line-1", "Bar 1 from the top: shakes 1 unit to the right and back, twice"
      part "lucide-animated-tornado-line-2", "Bar 2 from the top: shakes 2 units to the right and back, twice"
      part "lucide-animated-tornado-line-3", "Bar 3 from the top: shakes 3 units to the right and back, twice"
      part "lucide-animated-tornado-line-4", "Bar 4 from the top: shakes 4 units to the right and back, twice"
      part "lucide-animated-tornado-line-5", "Bar 5 from the top: shakes 5 units to the right and back, twice"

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
