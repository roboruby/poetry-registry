# frozen_string_literal: true

module Community
  module ReactAriaTailwindColorslider
    # Style dictionary for the slider: the css port's classes (gradient,
    # checkerboard, thumb position) plus the Tailwind frame, a grid with the
    # label and the muted, medium value over a rounded-md track, the label in
    # the react-aria-tailwind-field restyle. The 14rem width, the vertical
    # layout and the disabled fill live in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "community-react-aria-css-colorslider community-react-aria-tailwind-colorslider react-aria-tailwind-field grid grid-cols-[1fr_auto] items-center gap-2"

      element :label, "community-react-aria-css-colorslider-label"
      element :output, "community-react-aria-css-colorslider-output text-sm font-medium text-muted-foreground"
      element :track, "community-react-aria-css-colorslider-track relative col-span-2 touch-none select-none rounded-md"
      element :thumb, "community-react-aria-css-colorslider-thumb absolute -translate-x-1/2 -translate-y-1/2"
      element :input, "sr-only"
    end
  end
end
