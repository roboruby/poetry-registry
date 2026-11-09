# frozen_string_literal: true

module Community
  module LucideAnimatedWifi
    # Lucide's wifi icon, animated: hovered, the arcs fade out together, then spring back in from the nearest to the farthest. The server
    # renders the icon at rest; the motion is CSS keyframes from this item's
    # stylesheet and holds still under reduced motion.
    #
    # Adapted from lucide-animated/wifi (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons. The original drives the
    # paths with motion/react variants; the timing is CSS keyframes computed
    # from the same transitions.
    #
    # @example On its own hover
    #   <%= lucide_animated_wifi %>
    # @example Driven by the button around it
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_wifi(size: 20, trigger: :host) %> Connect
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_wifi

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

      part "lucide-animated-wifi", "The inline root holding the icon"
      part "lucide-animated-wifi-level-1", "The dot: its fade-out targets its own value, so it never moves"
      part "lucide-animated-wifi-level-2", "The nearest arc: fades out, then springs back in"
      part "lucide-animated-wifi-level-3", "The middle arc: fades out, then springs back in a beat later"
      part "lucide-animated-wifi-level-4", "The outer arc: fades out, then springs back in last"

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
