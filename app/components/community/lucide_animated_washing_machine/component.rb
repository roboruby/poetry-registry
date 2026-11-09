# frozen_string_literal: true

module Community
  module LucideAnimatedWashingMachine
    # Lucide's washing-machine icon whose body shudders and drum spins while hovered. Hovered, the body shudders sideways and the drum spins, bobbing slightly, for as long as the hover lasts. The server renders the icon at
    # rest; the motion is CSS keyframes from this item's stylesheet and holds
    # still under reduced motion.
    #
    # Adapted from lucide-animated/washing-machine (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons. The original drives the
    # shapes with motion/react variants; this port runs the same keyframes and
    # timing in CSS.
    #
    # @example On its own hover
    #   <%= lucide_animated_washing_machine %>
    # @example Driven by the button around it
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_washing_machine(size: 20, trigger: :host) %> Start wash
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_washing_machine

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

      part "lucide-animated-washing-machine", "The inline root holding the icon"
      part "lucide-animated-washing-machine-body", "The body (frame, dial, rect): shudders sideways"
      part "lucide-animated-washing-machine-drum", "The drum: spins and bobs"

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
