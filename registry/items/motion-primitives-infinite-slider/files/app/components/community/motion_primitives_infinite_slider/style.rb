# frozen_string_literal: true

module Community
  module MotionPrimitivesInfiniteSlider
    # The wrapper only fills its container; the loop is the marquee's.
    class Style < Poetry::Core::Style
      base "h-full w-full min-w-0 overflow-hidden"
    end
  end
end
