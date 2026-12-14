# frozen_string_literal: true

module Community
  module KiboUiMarquee
    # Style dictionary for the marquee: a clipped box with the two edge
    # fades laid over it (each from the page's background to clear, 96px
    # wide). The loop, its copies and its pauses are poetry_marquee's; the
    # item spacing and whether a hover pauses live in this item's stylesheet.
    class Style < Poetry::Core::Style
      base "relative w-full min-w-0 overflow-hidden"

      element :marquee, "min-w-0"
      element :fade, "pointer-events-none absolute top-0 bottom-0 z-10 h-full w-24 from-background to-transparent"
      element :left, "left-0 bg-linear-to-r"
      element :right, "right-0 bg-linear-to-l"
      element :item, "mx-2 shrink-0 object-contain"
    end
  end
end
