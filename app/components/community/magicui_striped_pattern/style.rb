# frozen_string_literal: true

module Community
  module MagicuiStripedPattern
    # Style dictionary for the pattern: an SVG laid over its parent, half a
    # pixel of stroke, never catching the pointer.
    class Style < Poetry::Core::Style
      base "pointer-events-none absolute inset-0 z-10 h-full w-full stroke-[0.5]"
    end
  end
end
