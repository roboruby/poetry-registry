# frozen_string_literal: true

module Community
  module ReactAriaCssColorarea
    # Style dictionary for the area: a square up to 14rem wide with the
    # theme's radius. The gradient, the thumb's position and the disabled
    # grey live in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "community-react-aria-css-colorarea relative block aspect-square w-full max-w-56 shrink-0 touch-none rounded-lg"

      element :thumb, "community-react-aria-css-colorarea-thumb absolute -translate-x-1/2 -translate-y-1/2"
      element :input, "sr-only"
    end
  end
end
