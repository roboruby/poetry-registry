# frozen_string_literal: true

module Community
  module MotionPrimitivesProgressiveBlur
    class Preview < Poetry::Core::Preview::Base
      def bottom = render_component(class: "absolute inset-x-0 bottom-0 h-24")
      def right = render_component(direction: "right", class: "absolute inset-y-0 right-0 w-24")
    end
  end
end
