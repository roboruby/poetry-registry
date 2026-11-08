# frozen_string_literal: true

module Community
  module MagicuiGridPattern
    # Style dictionary for the grid: an svg laid over its positioned parent
    # that never takes pointer events, lines and squares a faint muted tone.
    class Style < Poetry::Core::Style
      base "pointer-events-none absolute inset-0 h-full w-full fill-muted-foreground/30 stroke-muted-foreground/30"

      element :square, ""
    end
  end
end
