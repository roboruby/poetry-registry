# frozen_string_literal: true

module Community
  module ReactAriaTailwindColorwheel
    # Style dictionary for the wheel: a 200px square holding the ring and the
    # thumb's placer. The ring mask and the placement at the hue's angle are
    # react-aria-css-colorwheel's classes; this item's stylesheet repaints the
    # ring with the checkerboard and the disabled fill.
    class Style < Poetry::Core::Style
      base "community-react-aria-tailwind-colorwheel relative size-50 shrink-0 touch-none select-none"

      element :track, "community-react-aria-css-colorwheel-track absolute inset-0 rounded-full"
      element :thumb, "community-react-aria-css-colorwheel-thumb absolute flex -translate-x-1/2 -translate-y-1/2"
    end
  end
end
