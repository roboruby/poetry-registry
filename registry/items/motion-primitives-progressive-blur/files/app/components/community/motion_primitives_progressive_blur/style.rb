# frozen_string_literal: true

module Community
  module MotionPrimitivesProgressiveBlur
    # Style dictionary: the wrapper, and each blur band filling it.
    class Style < Poetry::Core::Style
      base "relative"

      element :layer, "pointer-events-none absolute inset-0 rounded-[inherit]"
    end
  end
end
