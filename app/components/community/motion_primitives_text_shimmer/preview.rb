# frozen_string_literal: true

module Community
  module MotionPrimitivesTextShimmer
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(text: "Generating code...")
      def slow = render_component(text: "Thinking it over", duration: 4, spread: 4)
    end
  end
end
