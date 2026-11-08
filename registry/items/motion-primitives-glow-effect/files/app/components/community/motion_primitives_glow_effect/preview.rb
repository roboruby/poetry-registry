# frozen_string_literal: true

module Community
  module MotionPrimitivesGlowEffect
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(mode: :rotate)
      def static = render_component(mode: :static, blur: :soft)
      def color_shift = render_component(mode: :color_shift, duration: 3, scale: 0.9)
    end
  end
end
