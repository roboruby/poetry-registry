# frozen_string_literal: true

module Community
  module LiquidGlassSlider
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(name: "brightness", label: "Brightness", value: 40, start_icon: :moon, end_icon: :sun)
      def volume = render_component(name: "volume", value: 60, start_icon: :volume)
      def colour = render_component(name: "green", label: "Green", color: "#34c759", value: 45)
      def small = render_component(name: "small", label: "Small", size: :sm, value: 30)
      def large = render_component(name: "large", label: "Large", size: :xl, value: 70)
      def no_value = render_component(name: "quiet", label: "No value shown", show_value: false)
      def clear_glass = render_component(name: "clear", label: "Clear at rest", rest_frost: 0, value: 55)
      def stepped = render_component(name: "opacity", label: "Opacity", min: 0, max: 1, step: 0.05, value: 0.5)
      def unlabelled = render_component(name: "level", label: "", show_value: false, "aria-label": "Level")
    end
  end
end
