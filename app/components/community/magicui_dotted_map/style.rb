# frozen_string_literal: true

module Community
  module MagicuiDottedMap
    # Style dictionary for the map: an svg as wide as its parent in the
    # muted foreground color, which the land dots take, and rings that
    # never catch the pointer. The pulse lives in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "block h-auto w-full text-muted-foreground"

      element :dots, ""
      element :marker, ""
      element :ring, "pointer-events-none"
      element :overlay, ""
    end
  end
end
