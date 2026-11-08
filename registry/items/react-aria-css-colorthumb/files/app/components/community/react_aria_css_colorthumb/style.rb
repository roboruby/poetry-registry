# frozen_string_literal: true

module Community
  module ReactAriaCssColorthumb
    # Style dictionary for the thumb: a 1.125rem circle. The fill, ring,
    # hairline, focus growth and disabled look live in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "community-react-aria-css-colorthumb inline-block size-4.5 shrink-0 rounded-full"
    end
  end
end
