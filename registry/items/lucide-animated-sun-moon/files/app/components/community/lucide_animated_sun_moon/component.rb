# frozen_string_literal: true

module Community
  module LucideAnimatedSunMoon
    # The Lucide sun-moon icon, animated: the crescent wobbles while the eight rays vanish and fade back in. It
    # renders at rest and animates with CSS on hover or keyboard focus, or
    # while a host element marked data-lucide-animated-host is hovered or
    # focused (trigger: :host), or while a script sets data-animate="true".
    # Decorative: hidden from assistive technology, so the link or button
    # around it carries the label.
    #
    # Adapted from lucide-animated/sun-moon (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons.
    #
    # @example In a button that runs it on hover and focus
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_sun_moon(size: 20, trigger: :host) %> Toggle theme
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_sun_moon

      AGENT_RULES = [
        "The icon is decorative: label the link or button around it.",
        "trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused."
      ].freeze

      option :size, :integer, default: 28, doc: "Width and height in px."
      option :stroke_width, :float, default: 2.0, doc: "The stroke width in viewBox units."
      option :trigger, :symbol, default: :self,
                                doc: ":self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused."

      part "lucide-animated-sun-moon", "The inline root holding the svg"
      part "lucide-animated-sun-moon-moon", "The crescent, which wobbles about its centre"
      part "lucide-animated-sun-moon-ray-1", "One of the eight rays, which fades in after its turn"
      part "lucide-animated-sun-moon-ray-2", "One of the eight rays, which fades in after its turn"
      part "lucide-animated-sun-moon-ray-3", "One of the eight rays, which fades in after its turn"
      part "lucide-animated-sun-moon-ray-4", "One of the eight rays, which fades in after its turn"
      part "lucide-animated-sun-moon-ray-5", "One of the eight rays, which fades in after its turn"
      part "lucide-animated-sun-moon-ray-6", "One of the eight rays, which fades in after its turn"
      part "lucide-animated-sun-moon-ray-7", "One of the eight rays, which fades in after its turn"
      part "lucide-animated-sun-moon-ray-8", "One of the eight rays, which fades in after its turn"

      private

      def root_attributes
        super("data-slot" => "lucide-animated-sun-moon", "data-trigger" => trigger_name)
      end

      def trigger_name = trigger.to_s == "host" ? "host" : "self"

      def stroke = stroke_width % 1 == 0 ? stroke_width.to_i : stroke_width
    end
  end
end
