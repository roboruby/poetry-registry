# frozen_string_literal: true

module Community
  module LucideAnimatedHeartPulse
    # The Lucide heart-pulse icon, animated: the pulse line draws in, then the
    # heart outline draws in, then the heart beats twice. It renders at rest
    # and animates with CSS on hover or keyboard focus, or while a host
    # element marked data-lucide-animated-host is hovered or focused
    # (trigger: :host), or while a script sets data-animate="true".
    # Decorative: hidden from assistive technology, so the link or button
    # around it carries the label.
    #
    # Adapted from lucide-animated/heart-pulse (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons.
    #
    # @example In a button that runs it on hover and focus
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_heart_pulse(size: 16, trigger: :host) %> Check vitals
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_heart_pulse

      AGENT_RULES = [
        "The icon is decorative: label the link or button around it.",
        "trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused."
      ].freeze

      option :size, :integer, default: 28, doc: "Width and height in px."
      option :stroke_width, :float, default: 2.0, doc: "The stroke width in viewBox units."
      option :trigger, :symbol, default: :self,
                                doc: ":self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused."

      part "lucide-animated-heart-pulse", "The inline root holding the svg"
      part "lucide-animated-heart-pulse-beat", "The group around the heart, which beats"
      part "lucide-animated-heart-pulse-heart", "The heart outline, which draws in after the line"
      part "lucide-animated-heart-pulse-line", "The pulse line, which draws in first"

      private

      def root_attributes
        super("data-slot" => "lucide-animated-heart-pulse", "data-trigger" => trigger_name)
      end

      def trigger_name = trigger.to_s == "host" ? "host" : "self"

      def stroke = stroke_width % 1 == 0 ? stroke_width.to_i : stroke_width
    end
  end
end
