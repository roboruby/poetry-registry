# frozen_string_literal: true

module Community
  module MagicuiGlyphMatrix
    # Style dictionary for the glyph matrix: a region as large as its
    # parent in the muted text color, and a canvas that never takes
    # pointer events.
    class Style < Poetry::Core::Style
      base "relative h-full w-full text-muted-foreground"

      element :canvas, "pointer-events-none absolute inset-0 block size-full"
    end
  end
end
