# frozen_string_literal: true

module Community
  module ReactAriaCssColorswatch
    # Style dictionary for the swatch: a 2rem circle. The colour layer over
    # the checkerboard and the inset ring live in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "community-react-aria-css-colorswatch inline-block size-8 shrink-0 rounded-full"
    end
  end
end
