# frozen_string_literal: true

module Community
  module LucideAnimatedSwitchCamera
    # The Lucide switch-camera icon, whose frame and arrow heads draw on together on hover or focus. It renders at
    # rest and animates with CSS on hover or keyboard focus, or while a host
    # element marked data-lucide-animated-host is hovered or focused
    # (trigger: :host), or while a script sets data-animate="true".
    # Decorative: hidden from assistive technology, so the link or button
    # around it carries the label.
    #
    # Adapted from lucide-animated/switch-camera (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons.
    #
    # @example In a button that runs it on hover and focus
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_switch_camera(size: 16, trigger: :host) %> Flip camera
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_switch_camera

      AGENT_RULES = [
        "The icon is decorative: label the link or button around it.",
        "trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused."
      ].freeze

      option :size, :integer, default: 24, doc: "Width and height in px."
      option :stroke_width, :float, default: 2.0, doc: "The stroke width in viewBox units."
      option :trigger, :symbol, default: :self,
                                doc: ":self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused."

      part "lucide-animated-switch-camera", "The inline root holding the svg"
      part "lucide-animated-switch-camera-frame-left", "The left half of the camera frame"
      part "lucide-animated-switch-camera-frame-right", "The right half of the camera frame"
      part "lucide-animated-switch-camera-arrow-bottom", "The lower arrow head"
      part "lucide-animated-switch-camera-arrow-top", "The upper arrow head"

      private

      def root_attributes
        super("data-slot" => "lucide-animated-switch-camera", "data-trigger" => trigger_name)
      end

      def trigger_name = trigger.to_s == "host" ? "host" : "self"

      def stroke = stroke_width % 1 == 0 ? stroke_width.to_i : stroke_width
    end
  end
end
