# frozen_string_literal: true

module Community
  module MotionPrimitivesSpotlight
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(size: 200)
      end
    end
  end
end
