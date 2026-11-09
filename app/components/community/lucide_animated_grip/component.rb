# frozen_string_literal: true

module Community
  module LucideAnimatedGrip
    # The Lucide grip icon, animated: nine dots dim and return in a staggered wave when hovered. It
    # renders at rest and animates with CSS on hover or keyboard focus, or
    # while a host element marked data-lucide-animated-host is hovered or
    # focused (trigger: :host), or while a script sets data-animate="true".
    # It runs once and ends at rest. Decorative: hidden from assistive
    # technology, so the link or button around it carries the label.
    #
    # Adapted from lucide-animated/grip (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons.
    #
    # @example In a button that runs it on hover and focus
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_grip(size: 20, trigger: :host) %> Reorder items
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_grip

      AGENT_RULES = [
        "The icon is decorative: label the link or button around it.",
        "trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused."
      ].freeze

      option :size, :integer, default: 28, doc: "Width and height in px."
      option :stroke_width, :float, default: 2.0, doc: "The stroke width in viewBox units."
      option :trigger, :symbol, default: :self,
                                doc: ":self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused."

      part "lucide-animated-grip", "The inline root holding the svg"
      part "lucide-animated-grip-dot-1", "Dot 1 in source order, delayed 0s"
      part "lucide-animated-grip-dot-2", "Dot 2 in source order, delayed 0.07s"
      part "lucide-animated-grip-dot-3", "Dot 3 in source order, delayed 0.14s"
      part "lucide-animated-grip-dot-4", "Dot 4 in source order, delayed 0.21s"
      part "lucide-animated-grip-dot-5", "Dot 5 in source order, delayed 0.28s"
      part "lucide-animated-grip-dot-6", "Dot 6 in source order, delayed 0.35s"
      part "lucide-animated-grip-dot-7", "Dot 7 in source order, delayed 0.42s"
      part "lucide-animated-grip-dot-8", "Dot 8 in source order, delayed 0.49s"
      part "lucide-animated-grip-dot-9", "Dot 9 in source order, delayed 0.56s"

      private

      def root_attributes
        super("data-slot" => "lucide-animated-grip", "data-trigger" => trigger_name)
      end

      def trigger_name = trigger.to_s == "host" ? "host" : "self"

      def stroke = stroke_width % 1 == 0 ? stroke_width.to_i : stroke_width
    end
  end
end
