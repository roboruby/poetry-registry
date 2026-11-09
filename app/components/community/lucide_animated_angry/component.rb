# frozen_string_literal: true

module Community
  module LucideAnimatedAngry
    # Lucide's angry face icon: hovered, the whole face swells and shakes once,
    # the brows tilt, the eyes pop and the mouth lifts. The server renders it
    # at rest; the motion is CSS keyframes and holds still under reduced motion.
    #
    # Adapted from lucide-animated/angry (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons. The original drives the
    # paths with motion/react variants; the motion here is CSS keyframes.
    #
    # @example On its own hover
    #   <%= lucide_animated_angry %>
    # @example Driven by the button around it
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_angry(size: 20, trigger: :host) %> Angry
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_angry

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

      part "lucide-animated-angry", "The inline root holding the icon"
      part "lucide-animated-angry-mouth", "The mouth: lifts 0.5px and back"
      part "lucide-animated-angry-left-eyebrow", "The left brow: tilts 20deg and back"
      part "lucide-animated-angry-right-eyebrow", "The right brow: tilts -20deg and back"
      part "lucide-animated-angry-eye", "An eye: swells and back"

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
