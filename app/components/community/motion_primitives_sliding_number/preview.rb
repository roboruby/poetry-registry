# frozen_string_literal: true

module Community
  module MotionPrimitivesSlidingNumber
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(value: 100)
      end

      def padded
        render_component(value: 7, pad_start: true)
      end

      def decimal
        render_component(value: -12.75)
      end
    end
  end
end
