# frozen_string_literal: true

module Community
  module LucideAnimatedRefreshCwOff
    # The Lucide refresh-cw-off icon, animated: the whole icon shakes left and right. It renders at rest
    # and animates with CSS on hover or keyboard focus, or while a host
    # element marked data-lucide-animated-host is hovered or focused
    # (trigger: :host), or while a script sets data-animate="true".
    # Decorative: hidden from assistive technology, so the link or button
    # around it carries the label.
    #
    # Adapted from lucide-animated/refresh-cw-off (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons.
    #
    # @example In a button that runs it on hover and focus
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_refresh_cw_off(size: 20, trigger: :host) %> Pause sync
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_refresh_cw_off

      AGENT_RULES = [
        "The icon is decorative: label the link or button around it.",
        "trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused."
      ].freeze

      option :size, :integer, default: 28, doc: "Width and height in px."
      option :stroke_width, :float, default: 2.0, doc: "The stroke width in viewBox units."
      option :trigger, :symbol, default: :self,
                                doc: ":self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused."

      part "lucide-animated-refresh-cw-off", "The inline root holding the svg"
      part "lucide-animated-refresh-cw-off-icon", "The whole svg, which shakes side to side"

      private

      def root_attributes
        super("data-slot" => "lucide-animated-refresh-cw-off", "data-trigger" => trigger_name)
      end

      def trigger_name = trigger.to_s == "host" ? "host" : "self"

      def stroke = stroke_width % 1 == 0 ? stroke_width.to_i : stroke_width
    end
  end
end
