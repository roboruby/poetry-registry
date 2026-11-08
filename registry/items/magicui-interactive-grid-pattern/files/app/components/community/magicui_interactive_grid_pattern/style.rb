# frozen_string_literal: true

module Community
  module MagicuiInteractiveGridPattern
    # Style dictionary: the svg fills its parent; squares are transparent
    # and fill on hover, slow to fade out and quick to fill.
    class Style < Poetry::Core::Style
      base "absolute inset-0 h-full w-full border border-border"

      element :square, "fill-transparent stroke-border transition-all duration-1000 ease-in-out hover:fill-muted-foreground/20 hover:duration-100 motion-reduce:transition-none"
    end
  end
end
