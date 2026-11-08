# frozen_string_literal: true

module Community
  module MagicuiAnimatedGridPattern
    # Style dictionary for the grid: an svg laid over its positioned
    # parent that never takes pointer events, its lines a faint muted
    # stroke, and the squares' layer free to draw past its edge. The fades
    # live in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "pointer-events-none absolute inset-0 h-full w-full fill-muted-foreground/30 stroke-muted-foreground/30"

      element :squares, "overflow-visible"
    end
  end
end
