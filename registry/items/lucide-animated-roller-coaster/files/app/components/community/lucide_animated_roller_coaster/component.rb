# frozen_string_literal: true

module Community
  module LucideAnimatedRollerCoaster
    # The Lucide roller-coaster icon, animated: its six posts draw on together, then the track draws in just after. It renders at rest
    # and animates with CSS on hover or keyboard focus, or while a host
    # element marked data-lucide-animated-host is hovered or focused
    # (trigger: :host), or while a script sets data-animate="true".
    # Decorative: hidden from assistive technology, so the link or button
    # around it carries the label.
    #
    # Adapted from lucide-animated/roller-coaster (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons.
    #
    # @example In a button that runs it on hover and focus
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_roller_coaster(size: 20, trigger: :host) %> Book a ride
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_roller_coaster

      AGENT_RULES = [
        "The icon is decorative: label the link or button around it.",
        "trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused."
      ].freeze

      option :size, :integer, default: 28, doc: "Width and height in px."
      option :stroke_width, :float, default: 2.0, doc: "The stroke width in viewBox units."
      option :trigger, :symbol, default: :self,
                                doc: ":self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused."

      part "lucide-animated-roller-coaster", "The inline root holding the svg"
      part "lucide-animated-roller-coaster-post-1", "Support post 1"
      part "lucide-animated-roller-coaster-post-2", "Support post 2"
      part "lucide-animated-roller-coaster-post-3", "Support post 3"
      part "lucide-animated-roller-coaster-post-4", "Support post 4"
      part "lucide-animated-roller-coaster-post-5", "Support post 5"
      part "lucide-animated-roller-coaster-post-6", "Support post 6"
      part "lucide-animated-roller-coaster-track", "The looping track"

      private

      def root_attributes
        super("data-slot" => "lucide-animated-roller-coaster", "data-trigger" => trigger_name)
      end

      def trigger_name = trigger.to_s == "host" ? "host" : "self"

      def stroke = stroke_width % 1 == 0 ? stroke_width.to_i : stroke_width
    end
  end
end
