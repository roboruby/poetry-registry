# frozen_string_literal: true

module Community
  module MotionPrimitivesBorderTrail
    # A small block of color that circles the border of its container. A
    # masked overlay shows only the border ring; a square rides a CSS
    # offset-path around it. Decorative and inert to pointers.
    #
    # Adapted from @motion-primitives/border-trail (MIT),
    # https://github.com/ibelick/motion-primitives.
    #
    # @example Inside a rounded card
    #   <div class="relative rounded-xl border"><%= motion_primitives_border_trail(size: 80) %></div>
    class Component < Poetry::Core::Component
      helper :motion_primitives_border_trail

      AGENT_RULES = [
        "Place inside a relatively positioned container with rounded corners; the trail follows the container's radius.",
        "size: is the trail's width in px, duration: is seconds per lap, color: is any CSS color."
      ].freeze

      option :size, :integer, default: 60, doc: "Trail size in px."
      option :duration, :float, default: 5, doc: "Seconds per lap."
      option :color, :string, default: "var(--muted-foreground)", doc: "Trail color, any CSS color."

      part "motion-primitives-border-trail", "The masked ring overlay"
      part "motion-primitives-border-trail-dot", "The traveling block"

      private

      def dot_style
        "width: #{size}px; offset-path: rect(0 auto auto 0 round #{size}px); " \
          "--trail-color: #{color}; --trail-duration: #{duration}s"
      end
    end
  end
end
