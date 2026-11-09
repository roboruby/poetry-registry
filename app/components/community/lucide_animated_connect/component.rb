# frozen_string_literal: true

module Community
  module LucideAnimatedConnect
    # Lucide's connect icon, animated: hovered, the plug and the socket slide together along the diagonal while the two spark ends and the two prongs stretch toward the join. The server renders the
    # icon at rest; the motion is CSS keyframes from this item's stylesheet
    # and holds still under reduced motion.
    #
    # Adapted from lucide-animated/connect (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons. The original drives the
    # paths with motion/react variants; the springs are CSS linear() easings
    # computed from the same stiffness and damping.
    #
    # @example On its own hover
    #   <%= lucide_animated_connect %>
    # @example Driven by the button around it
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_connect(size: 16, trigger: :host) %> Link account
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_connect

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

      part "lucide-animated-connect", "The inline root holding the icon"
      part "lucide-animated-connect-end-top", "The top-right spark end: its path stretches"
      part "lucide-animated-connect-end-bottom", "The bottom-left spark end: its path stretches"
      part "lucide-animated-connect-socket", "The socket: slides toward the plug"
      part "lucide-animated-connect-prong-near", "The near prong: shrinks toward the join"
      part "lucide-animated-connect-prong-far", "The far prong: shrinks toward the join"
      part "lucide-animated-connect-plug", "The plug: slides toward the socket"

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
