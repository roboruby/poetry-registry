# frozen_string_literal: true

module Community
  module AstryxComponentVisuallyHidden
    # The clip block: a 1px box clipped to nothing and pinned to the top
    # inline-start corner, that takes no pointer and no selection. It is the
    # one class list the element wears, and a caller's classes never join it.
    class Style < Poetry::Core::Style
      CLASSES = "sr-only [clip:rect(0,0,0,0)] top-0 start-0 pointer-events-none select-none"

      base CLASSES
    end
  end
end
