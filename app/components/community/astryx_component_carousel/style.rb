# frozen_string_literal: true

module Community
  module AstryxComponentCarousel
    # The wrapper is positioned for the pills' layer and never wider than
    # its container. Poetry's track becomes the original's row: no gutter,
    # as wide as its items, centred on their height; each item keeps its
    # own width with no gutter of its own. The pills' layer covers the row
    # and passes the pointer through to it, and the pills take it back.
    # The steps' classes are written out whole so the stylesheet build
    # finds every one. The rest of the look is in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "astryx-component-carousel relative min-w-0 max-w-full"

      element :track, "ml-0 w-max items-center"
      element :item, "flex basis-auto pl-0 scroll-ml-0"
      element :controls, "astryx-component-button pointer-events-none absolute inset-0 flex items-center justify-between"
      element :previous, "pointer-events-auto flex rounded-full bg-popover"
      element :next, "pointer-events-auto flex rounded-full bg-popover"

      # The gap between items, per step.
      GAP = { 0 => "gap-0", 0.5 => "gap-0.5", 1 => "gap-1", 1.5 => "gap-1.5", 2 => "gap-2", 3 => "gap-3", 4 => "gap-4" }.freeze

      # The gutter at both ends of the row, per step.
      PADDING = {
        0 => "px-0", 0.5 => "px-0.5", 1 => "px-1", 1.5 => "px-1.5", 2 => "px-2", 3 => "px-3", 4 => "px-4",
        5 => "px-5", 6 => "px-6", 8 => "px-8", 10 => "px-10"
      }.freeze

      # Each item's snap area reaches back over the gutter, so a stop
      # leaves the gutter showing, as the original's scroll padding does.
      SNAP_MARGIN = {
        0 => "scroll-ml-0", 0.5 => "scroll-ml-0.5", 1 => "scroll-ml-1", 1.5 => "scroll-ml-1.5", 2 => "scroll-ml-2",
        3 => "scroll-ml-3", 4 => "scroll-ml-4", 5 => "scroll-ml-5", 6 => "scroll-ml-6", 8 => "scroll-ml-8", 10 => "scroll-ml-10"
      }.freeze
    end
  end
end
