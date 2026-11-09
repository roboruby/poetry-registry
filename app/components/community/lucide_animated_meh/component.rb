# frozen_string_literal: true

module Community
  module LucideAnimatedMeh
    # Lucide's meh icon, animated: hovered, it wobbles while its mouth and eyes shift.
    # The server renders the icon at rest; the motion is CSS keyframes from
    # this item's stylesheet and holds still under reduced motion.
    #
    # Adapted from lucide-animated/meh (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons. The original drives the
    # icon with motion/react variants.
    #
    # @example On its own hover
    #   <%= lucide_animated_meh %>
    # @example Driven by the button around it
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_meh(size: 20, trigger: :host) %> Rate it okay
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_meh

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

      part "lucide-animated-meh", "The inline root holding the icon"
      part "lucide-animated-meh-svg", "The whole face: wobbles about its centre"
      part "lucide-animated-meh-mouth", "The mouth: stretches and shifts"
      part "lucide-animated-meh-eye-left", "The left eye: swells and shifts"
      part "lucide-animated-meh-eye-right", "The right eye: swells and shifts"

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
