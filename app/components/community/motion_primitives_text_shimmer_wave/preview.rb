# frozen_string_literal: true

module Community
  module MotionPrimitivesTextShimmerWave
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(text: "Creating your workspace")
      def slow = render_component(text: "Text Shimmer Wave", as: :h2, duration: 2, spread: 2, z_distance: 20)
    end
  end
end
