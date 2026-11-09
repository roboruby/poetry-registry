# frozen_string_literal: true

module Community
  module LucideAnimatedSlidersHorizontal
    # Lucide's sliders-horizontal icon: hovered, each of the three tracks and its knob slides along the track and holds there for as long as the hover lasts. The server renders the icon at rest; the motion is CSS
    # keyframes from this item's stylesheet and holds still under reduced
    # motion.
    #
    # Adapted from lucide-animated/sliders-horizontal (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons. The original drives the
    # icon with motion/react variants; the spring is a CSS linear() easing
    # computed from the same stiffness and damping.
    #
    # @example On its own hover
    #   <%= lucide_animated_sliders_horizontal %>
    # @example Driven by the button around it
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_sliders_horizontal(size: 20, trigger: :host) %> Adjust filters
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_sliders_horizontal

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

      part "lucide-animated-sliders-horizontal", "The inline root holding the icon"
    part "lucide-animated-sliders-horizontal-track-1", "A track bar: slides along its track"
    part "lucide-animated-sliders-horizontal-track-2", "A track bar: slides along its track"
    part "lucide-animated-sliders-horizontal-track-3", "A track bar: slides along its track"
    part "lucide-animated-sliders-horizontal-track-4", "A track bar: slides along its track"
    part "lucide-animated-sliders-horizontal-track-5", "A track bar: slides along its track"
    part "lucide-animated-sliders-horizontal-track-6", "A track bar: slides along its track"
    part "lucide-animated-sliders-horizontal-knob-1", "A knob: slides along its track"
    part "lucide-animated-sliders-horizontal-knob-2", "A knob: slides along its track"
    part "lucide-animated-sliders-horizontal-knob-3", "A knob: slides along its track"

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
