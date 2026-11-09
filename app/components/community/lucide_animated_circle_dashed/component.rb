# frozen_string_literal: true

module Community
  module LucideAnimatedCircleDashed
    # The Lucide circle-dashed icon, animated: the eight dashes of the ring, which fade back in one after another. It renders at
    # rest and animates with CSS on hover or keyboard focus, or while a host
    # element marked data-lucide-animated-host is hovered or focused
    # (trigger: :host), or while a script sets data-animate="true".
    # Decorative: hidden from assistive technology, so the link or button
    # around it carries the label.
    #
    # Adapted from lucide-animated/circle-dashed (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons.
    #
    # @example In a button that runs it on hover and focus
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_circle_dashed(size: 16, trigger: :host) %> Reload
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_circle_dashed

      AGENT_RULES = [
        "The icon is decorative: label the link or button around it.",
        "trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused."
      ].freeze

      option :size, :integer, default: 28, doc: "Width and height in px."
      option :stroke_width, :float, default: 2.0, doc: "The stroke width in viewBox units."
      option :trigger, :symbol, default: :self,
                                doc: ":self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused."

      part "lucide-animated-circle-dashed", "The inline root holding the svg"
      part "lucide-animated-circle-dashed-dash-1", "Dash 1 of the ring, which fades in 0.1s after the first step"
      part "lucide-animated-circle-dashed-dash-2", "Dash 2 of the ring, which fades in 0.2s after the first step"
      part "lucide-animated-circle-dashed-dash-3", "Dash 3 of the ring, which fades in 0.30000000000000004s after the first step"
      part "lucide-animated-circle-dashed-dash-4", "Dash 4 of the ring, which fades in 0.4s after the first step"
      part "lucide-animated-circle-dashed-dash-5", "Dash 5 of the ring, which fades in 0.5s after the first step"
      part "lucide-animated-circle-dashed-dash-6", "Dash 6 of the ring, which fades in 0.6000000000000001s after the first step"
      part "lucide-animated-circle-dashed-dash-7", "Dash 7 of the ring, which fades in 0.7000000000000001s after the first step"
      part "lucide-animated-circle-dashed-dash-8", "Dash 8 of the ring, which fades in 0.8s after the first step"

      private

      def root_attributes
        super("data-slot" => "lucide-animated-circle-dashed", "data-trigger" => trigger_name)
      end

      def trigger_name = trigger.to_s == "host" ? "host" : "self"

      def stroke = stroke_width % 1 == 0 ? stroke_width.to_i : stroke_width
    end
  end
end
