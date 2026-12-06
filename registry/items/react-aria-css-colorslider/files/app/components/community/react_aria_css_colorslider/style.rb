# frozen_string_literal: true

module Community
  module ReactAriaCssColorslider
    # Style dictionary for the slider: a grid with the label and the value
    # over a 1.5rem track with the theme's radius. The track's gradient and
    # checkerboard, the thumb's position and the vertical layout live in the
    # item's stylesheet.
    class Style < Poetry::Core::Style
      base "community-react-aria-css-colorslider grid grid-cols-[1fr_auto] gap-1"

      # The original's form label: a normal line box with 8px under it.
      element :label, "community-react-aria-css-colorslider-label mb-2 leading-[normal]"
      element :output, "community-react-aria-css-colorslider-output text-end text-sm text-foreground tabular-nums"
      element :track, "community-react-aria-css-colorslider-track relative col-span-2 touch-none select-none rounded-lg"
      element :thumb, "community-react-aria-css-colorslider-thumb absolute -translate-x-1/2 -translate-y-1/2"
      element :input, "sr-only"
    end
  end
end
