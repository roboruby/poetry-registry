# frozen_string_literal: true

module Community
  module MagicuiPulsatingButton
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "Get started" }
      def ripple = render_component(variant: :ripple) { "Join the waitlist" }
      def colored = render_component(pulse_color: "var(--chart-2)", duration: "2s", distance: "12px") { "Subscribe" }
    end
  end
end
