# frozen_string_literal: true

module Community
  module MotionPrimitivesAnimatedNumber
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(value: 12_480, class: "text-4xl font-semibold")
      def counting = render_component(value: 12_480, from: 0, class: "text-4xl font-semibold")
    end
  end
end
