# frozen_string_literal: true

module Community
  module LiquidGlassCheckbox
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(label: "Remember this device")
      def unchecked = render_component(label: "Remember this device", checked: false)
      def circle = render_component(label: "Circle", shape: :circle, checked: false)
      def colour = render_component(label: "Green", color: "#34c759")
      def large = render_component(label: "Large", size: :lg)
      def described = render_component(label: "Email me", description: "At most once a week.", name: "email_me")
      def disabled = render_component(label: "Locked", disabled: true)
      def alone = render_component(size: :sm, "aria-label": "Select row")
    end
  end
end
