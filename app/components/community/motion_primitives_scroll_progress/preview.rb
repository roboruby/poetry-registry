# frozen_string_literal: true

module Community
  module MotionPrimitivesScrollProgress
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def bottom = render_component(position: :bottom)
    end
  end
end
