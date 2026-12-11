# frozen_string_literal: true

module Community
  module CultUiHaloSwitch
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(name: "notifications", label: "Notifications", checked: true)
      def off = render_component(name: "alerts", label: "Alerts")
      def small = render_component(name: "compact", label: "Compact mode", size: :sm)
      def solid = render_component(name: "solid", label: "Solid shell", checked: true, translucent: false)
      def disabled = render_component(name: "locked", label: "Locked", checked: true, disabled: true)
    end
  end
end
