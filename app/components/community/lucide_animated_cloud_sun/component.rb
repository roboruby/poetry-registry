# frozen_string_literal: true

module Community
  module LucideAnimatedCloudSun
    # Lucide's cloud-sun icon, animated: hovered, the cloud shivers while the sun rays flicker back on in turn. The server
    # renders the icon at rest; the motion is CSS keyframes from this
    # item's stylesheet and holds still under reduced motion.
    #
    # Adapted from lucide-animated/cloud-sun (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons. The original drives the
    # SVG with motion/react variants; here each is a CSS keyframe.
    #
    # @example On its own hover
    #   <%= lucide_animated_cloud_sun %>
    # @example Driven by the button around it
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_cloud_sun(size: 16, trigger: :host) %> Forecast
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_cloud_sun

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

      part "lucide-animated-cloud-sun", "The inline root holding the icon"
      part "lucide-animated-cloud-sun-cloud", "The cloud: shivers diagonally"
      part "lucide-animated-cloud-sun-sun-1", "Sun ray 1: fades in at 0.1s"
      part "lucide-animated-cloud-sun-sun-2", "Sun ray 2: fades in at 0.2s"
      part "lucide-animated-cloud-sun-sun-3", "Sun ray 3: fades in at 0.3s"
      part "lucide-animated-cloud-sun-sun-4", "Sun ray 4: fades in at 0.4s"
      part "lucide-animated-cloud-sun-sun-5", "The sun arc: fades in at 0.5s"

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
