# frozen_string_literal: true

module Community
  module MagicuiAnimatedCircularProgressBar
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(value: 70)
      def empty = render_component(value: 0)
      def at_the_limit = render_component(value: 90)
      def full = render_component(value: 100)
      def range = render_component(value: 3, max: 4, label: "Seats taken")
      def recolored = render_component(value: 60, indicator_class: "stroke-chart-4")
    end
  end
end
