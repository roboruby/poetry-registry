# frozen_string_literal: true

module Community
  module MagicuiHexagonPattern
    # Style dictionary: an SVG laid over its box, ignoring the pointer, in the
    # muted foreground at a low alpha for both outline and filled cells.
    class Style < Poetry::Core::Style
      base "pointer-events-none absolute inset-0 h-full w-full fill-muted-foreground/30 stroke-muted-foreground/30"

      element :outline, "fill-none"
      element :cells, "overflow-visible"
    end
  end
end
