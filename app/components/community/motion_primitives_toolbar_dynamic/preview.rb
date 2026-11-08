# frozen_string_literal: true

module Community
  module MotionPrimitivesToolbarDynamic
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component
      end

      def open
        render_component(open: true)
      end
    end
  end
end
