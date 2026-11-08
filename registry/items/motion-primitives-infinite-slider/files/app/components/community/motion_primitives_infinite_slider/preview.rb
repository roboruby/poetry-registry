# frozen_string_literal: true

module Community
  module MotionPrimitivesInfiniteSlider
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "<span>One</span><span>Two</span><span>Three</span>".html_safe }
    end
  end
end
