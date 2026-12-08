# frozen_string_literal: true

module Community
  module MotionPrimitivesInfiniteSlider
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "<span>One</span><span>Two</span><span>Three</span>".html_safe }

      def speed
        render_component(speed: 100, speed_on_hover: 20, hover_duration: 60) do
          "<span>One</span><span>Two</span><span>Three</span>".html_safe
        end
      end
    end
  end
end
