# frozen_string_literal: true

module Community
  module LiquidGlassSwitch
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(label: "Notifications", description: "Banners and sounds", checked: true)
      def off = render_component(label: "Notifications")
      def colour = render_component(label: "Green", color: "#34c759", checked: true)
      def large = render_component(label: "Large", size: :lg, checked: true)
      def label_left = render_component(label: "Wi-Fi", label_side: :left, checked: true)
      def disabled = render_component(label: "Locked", disabled: true)
      def alone = render_component(size: :sm, "aria-label": "Dark mode")
    end
  end
end
