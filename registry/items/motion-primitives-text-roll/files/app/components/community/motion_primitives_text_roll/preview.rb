# frozen_string_literal: true

module Community
  module MotionPrimitivesTextRoll
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(text: "Hello world")
      def slow = render_component(text: "Slow roll", duration: 0.9, stagger: 0.15)
    end
  end
end
