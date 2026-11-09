# frozen_string_literal: true

module Community
  module LucideAnimatedWaypoints
    # Lucide's waypoints icon whose stops and links draw in one after another while hovered. The server
    # renders the icon at rest, drawn; the motion is CSS keyframes from
    # this item's stylesheet and holds still under reduced motion.
    #
    # Adapted from lucide-animated/waypoints (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons. The original drives the
    # paths with motion/react variants; the same timings are CSS keyframes.
    #
    # @example On its own hover
    #   <%= lucide_animated_waypoints %>
    # @example Driven by the button around it
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_waypoints(size: 20, trigger: :host) %> Plan stops
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_waypoints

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

      part "lucide-animated-waypoints", "The inline root holding the icon"
      part "lucide-animated-waypoints-circle-top", "The top stop"
      part "lucide-animated-waypoints-path-1", "The first link"
      part "lucide-animated-waypoints-circle-left", "The left stop"
      part "lucide-animated-waypoints-path-2", "The middle link"
      part "lucide-animated-waypoints-circle-right", "The right stop"
      part "lucide-animated-waypoints-path-3", "The last link"
      part "lucide-animated-waypoints-circle-bottom", "The bottom stop"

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
