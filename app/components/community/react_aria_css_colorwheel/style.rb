# frozen_string_literal: true

module Community
  module ReactAriaCssColorwheel
    # Style dictionary for the wheel: a 200px square holding the ring and
    # the thumb's placer, which the stylesheet moves to the hue's angle.
    class Style < Poetry::Core::Style
      base "community-react-aria-css-colorwheel relative size-50 shrink-0 touch-none select-none"

      element :track, "community-react-aria-css-colorwheel-track absolute inset-0 rounded-full"
      element :thumb, "community-react-aria-css-colorwheel-thumb absolute flex -translate-x-1/2 -translate-y-1/2"
    end
  end
end
