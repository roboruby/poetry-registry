# frozen_string_literal: true

module Community
  module MotionPrimitivesTextScramble
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(text: "Text scramble", as: :h2)
      end
    end
  end
end
