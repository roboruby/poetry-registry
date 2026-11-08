# frozen_string_literal: true

module Community
  module MotionPrimitivesSpinningText
    # Style dictionary: a relative box that turns forever, and letters
    # absolutely placed at its center before the inline transform moves them.
    class Style < Poetry::Core::Style
      base "relative animate-[community-motion-primitives-spinning-text-spin_10s_linear_infinite] motion-reduce:animate-none"

      element :letter, "absolute left-1/2 top-1/2 inline-block"
    end
  end
end
