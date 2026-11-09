# frozen_string_literal: true

module Community
  module LucideAnimatedPhilippinePeso
    # Lucide's philippine-peso icon whose letter draws in and whose two bars follow while hovered. The server renders the icon at rest. Hovered, the P draws in, then the two bars draw across. The motion is CSS
    # keyframes from this item's stylesheet and holds still under reduced
    # motion.
    #
    # Adapted from lucide-animated/philippine-peso (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons. The original drives the
    # paths with motion/react variants.
    #
    # @example On its own hover
    #   <%= lucide_animated_philippine_peso %>
    # @example Driven by the button around it
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_philippine_peso(size: 20, trigger: :host) %> Pay in pesos
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_philippine_peso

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

      part "lucide-animated-philippine-peso", "The inline root holding the icon"
      part "lucide-animated-philippine-peso-main", "The P: draws in"
      part "lucide-animated-philippine-peso-bar-1", "Upper bar: draws in after a delay"
      part "lucide-animated-philippine-peso-bar-2", "Lower bar: draws in after a delay"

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
