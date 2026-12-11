# frozen_string_literal: true

module Community
  module CultUiSquiggleArrow
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def bouncy = render_component(variant: :bouncy, class: "text-primary")
      def smooth_down = render_component(variant: :smooth, direction: :down)
      def large = render_component(width: 300, height: 150, stroke_width: 4)
    end
  end
end
