# frozen_string_literal: true

module Community
  module MotionPrimitivesCursor
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { helpers.poetry_icon(name: :"mouse-pointer-2") }
      def attached = render_component(attach_to_parent: true, spring: :gentle, presence: :scale) { helpers.poetry_icon(name: :plus) }
    end
  end
end
