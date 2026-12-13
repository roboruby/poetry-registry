# frozen_string_literal: true

module Community
  module LiquidGlassSlideToConfirm
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(pending_label: "Sending", success_label: "Sent") { "Slide to send $240" }
      def large = render_component(size: :xl, success_label: "Sent", reset_after: 2600, class: "max-w-64") { "Send" }
      def bare = render_component(size: :lg, fill: false, mirror: true, success_label: "Stopped") { "Slide to stop" }
      def small = render_component(size: :sm, shimmer: false, success_label: "Unlocked") { "Slide to unlock" }
      def disabled = render_component(disabled: true) { "Slide to send $240" }
    end
  end
end
