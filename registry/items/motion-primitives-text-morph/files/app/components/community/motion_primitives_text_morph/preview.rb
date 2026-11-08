# frozen_string_literal: true

module Community
  module MotionPrimitivesTextMorph
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(text: "Craft", class: "text-5xl font-medium")
      def inline = render_component(text: "Continue", as: :span)
    end
  end
end
