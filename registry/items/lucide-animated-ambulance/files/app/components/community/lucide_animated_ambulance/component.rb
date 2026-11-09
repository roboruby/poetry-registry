# frozen_string_literal: true

module Community
  module LucideAnimatedAmbulance
    # Lucide's ambulance icon on the move: hovered, the van bobs, both wheels
    # turn, the cross pulses and three speed lines stream out behind it, for as
    # long as the hover lasts. The server renders it at rest, speed lines
    # hidden; the motion is CSS keyframes and holds still under reduced motion.
    #
    # Adapted from lucide-animated/ambulance (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons. The original drives the
    # paths with motion/react variants; the motion here is CSS keyframes.
    #
    # @example On its own hover
    #   <%= lucide_animated_ambulance %>
    # @example Driven by the button around it
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_ambulance(size: 20, trigger: :host) %> Ambulance
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_ambulance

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

      part "lucide-animated-ambulance", "The inline root holding the icon"
      part "lucide-animated-ambulance-speed", "A speed line: hidden at rest, streams backwards while animating"
      part "lucide-animated-ambulance-body", "The van body: bobs"
      part "lucide-animated-ambulance-cross", "The medical cross: pulses"
      part "lucide-animated-ambulance-wheel-carrier", "A wheel's wrapper: bobs with the body"
      part "lucide-animated-ambulance-wheel", "A wheel: turns about its own centre"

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
