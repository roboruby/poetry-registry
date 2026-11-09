# frozen_string_literal: true

module Community
  module ReactAriaTailwindColorarea
    # Style dictionary for the area: the css port's classes (its gradient
    # and thumb position) plus the Tailwind frame, a square up to 14rem wide
    # with rounded-lg corners. The disabled fill lives in the stylesheet.
    class Style < Poetry::Core::Style
      base "community-react-aria-css-colorarea community-react-aria-tailwind-colorarea relative block aspect-square w-full max-w-56 shrink-0 touch-none rounded-lg"

      element :thumb, "community-react-aria-css-colorarea-thumb absolute -translate-x-1/2 -translate-y-1/2"
      element :input, "sr-only"
    end
  end
end
