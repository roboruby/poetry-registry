# frozen_string_literal: true

module Community
  module MotionPrimitivesBorderTrail
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(size: 60)
    end
  end
end
