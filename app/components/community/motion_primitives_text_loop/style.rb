# frozen_string_literal: true

module Community
  module MotionPrimitivesTextLoop
    # Style dictionary: the original's relative, inline, unwrapped box.
    class Style < Poetry::Core::Style
      base "relative inline-block whitespace-nowrap"
    end
  end
end
