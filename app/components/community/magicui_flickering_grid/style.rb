# frozen_string_literal: true

module Community
  module MagicuiFlickeringGrid
    # Style dictionary for the flickering grid: a region as large as its
    # parent in the text color, and a canvas laid over all of it that never
    # takes pointer events.
    class Style < Poetry::Core::Style
      base "relative h-full w-full text-foreground"

      element :canvas, "pointer-events-none absolute inset-0 size-full"
    end
  end
end
