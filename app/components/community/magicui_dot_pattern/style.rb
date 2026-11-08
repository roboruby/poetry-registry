# frozen_string_literal: true

module Community
  module MagicuiDotPattern
    # Style dictionary for the dot pattern: an svg laid over its positioned
    # parent that never takes pointer events, its dots the text color. The
    # pulse lives in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "pointer-events-none absolute inset-0 h-full w-full text-muted-foreground/60"
    end
  end
end
