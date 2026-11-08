# frozen_string_literal: true

module Community
  module MotionPrimitivesSpinningText
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(text: "Poetry * Ruby * Rails * ", class: "size-40")
      def reverse = render_component(text: "Poetry * Ruby * Rails * ", reverse: true, class: "size-40")
    end
  end
end
