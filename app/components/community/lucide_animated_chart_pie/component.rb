# frozen_string_literal: true

module Community
  module LucideAnimatedChartPie
    # The Lucide chart-pie icon, whose slice springs out toward the top right on hover or focus. The server renders the icon at rest; the motion is
    # CSS keyframes from this item's stylesheet and holds still under
    # reduced motion. Decorative: hidden from assistive technology, so the
    # link or button around it carries the label.
    #
    # Adapted from lucide-animated/chart-pie (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons. The original drives the
    # paths with motion/react variants; here they are CSS keyframes.
    #
    # @example On its own hover
    #   <%= lucide_animated_chart_pie %>
    # @example Driven by the button around it
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_chart_pie(size: 16, trigger: :host) %> Break down
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_chart_pie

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

      part "lucide-animated-chart-pie", "The inline root holding the icon"
      part "lucide-animated-chart-pie-slice", "The detached slice: springs 1.1 right and 1.1 up"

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
