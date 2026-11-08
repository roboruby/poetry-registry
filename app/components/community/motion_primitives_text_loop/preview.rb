# frozen_string_literal: true

module Community
  module MotionPrimitivesTextLoop
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(items: [ "Fast", "Simple", "Yours" ])
      def slow = render_component(items: [ "Design", "Build", "Ship" ], interval: 4, class: "font-semibold")
    end
  end
end
