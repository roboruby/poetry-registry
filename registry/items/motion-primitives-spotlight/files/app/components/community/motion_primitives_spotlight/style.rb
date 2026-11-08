# frozen_string_literal: true

module Community
  module MotionPrimitivesSpotlight
    # Style dictionary: an absolute, blurred, round layer the size of
    # --spotlight-size, hidden until data-active. Its place and gradient live
    # in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "pointer-events-none absolute size-(--spotlight-size) rounded-full blur-xl opacity-0 transition-opacity duration-200 data-active:opacity-100"
    end
  end
end
