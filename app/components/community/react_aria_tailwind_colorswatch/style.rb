# frozen_string_literal: true

module Community
  module ReactAriaTailwindColorswatch
    # Style dictionary for the swatch: a 2rem box with a rounded-md corner and
    # a foreground/10 hairline. The colour layer over the checkerboard lives in
    # the item's stylesheet.
    class Style < Poetry::Core::Style
      base "react-aria-tailwind-colorswatch inline-block h-8 w-8 shrink-0 box-border rounded-md border border-foreground/10"
    end
  end
end
