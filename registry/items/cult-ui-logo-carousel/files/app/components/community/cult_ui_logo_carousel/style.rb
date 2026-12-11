# frozen_string_literal: true

module Community
  module CultUiLogoCarousel
    # The board's classes: the original's row, its clipped columns (smaller
    # on a phone) and its logos, centred and held inside the column.
    class Style < Poetry::Core::Style
      base "flex w-fit max-w-full space-x-4"

      element :column, "relative h-14 w-24 overflow-hidden md:h-24 md:w-48"
      element :logo, "absolute inset-0 items-center justify-center [&:not([hidden])]:flex"
      element :graphic, "h-20 max-h-[80%] w-20 max-w-[80%] object-contain md:h-32 md:w-32"
    end
  end
end
