# frozen_string_literal: true

module Community
  module LucideAnimatedCloudRainWind
    # The Lucide cloud-rain-wind icon, animated: its three slanted rain lines pulse in turn on hover or focus. It
    # renders at rest and animates with CSS on hover or keyboard focus, or
    # while a host element marked data-lucide-animated-host is hovered or
    # focused (trigger: :host), or while a script sets data-animate="true".
    # Decorative: hidden from assistive technology, so the link or button
    # around it carries the label.
    #
    # Adapted from lucide-animated/cloud-rain-wind (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons.
    #
    # @example In a button that runs it on hover and focus
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_cloud_rain_wind(size: 16, trigger: :host) %> View radar
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_cloud_rain_wind

      AGENT_RULES = [
        "The icon is decorative: label the link or button around it.",
        "trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused."
      ].freeze

      option :size, :integer, default: 28, doc: "Width and height in px."
      option :stroke_width, :float, default: 2.0, doc: "The stroke width in viewBox units."
      option :trigger, :symbol, default: :self,
                                doc: ":self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused."

      part "lucide-animated-cloud-rain-wind", "The inline root holding the svg"
      part "lucide-animated-cloud-rain-wind-line-1", "A slanted rain line, which fades to 20% and back in a loop, each one 0.2s after the last"
      part "lucide-animated-cloud-rain-wind-line-2", "A slanted rain line, which fades to 20% and back in a loop, each one 0.2s after the last"
      part "lucide-animated-cloud-rain-wind-line-3", "A slanted rain line, which fades to 20% and back in a loop, each one 0.2s after the last"

      private

      def root_attributes
        super("data-slot" => "lucide-animated-cloud-rain-wind", "data-trigger" => trigger_name)
      end

      def trigger_name = trigger.to_s == "host" ? "host" : "self"

      def stroke = stroke_width % 1 == 0 ? stroke_width.to_i : stroke_width
    end
  end
end
