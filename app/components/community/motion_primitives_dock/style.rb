# frozen_string_literal: true

module Community
  module MotionPrimitivesDock
    # Style dictionary for the dock: a sideways scroller with the muted
    # panel at its bottom (both their heights live in the item's
    # stylesheet), its items along the bottom, round 40px items with an
    # icon half their size, and a small bordered label (its placement and
    # reveal live in the item's stylesheet). An item is the border tone laid
    # over the panel's own: solid, so the panel's edge does not show through
    # one that has grown past it, where a theme's border is translucent.
    class Style < Poetry::Core::Style
      base "mx-2 flex max-w-full items-end overflow-x-auto [scrollbar-width:none]"

      element :panel, "mx-auto shrink-0 items-end gap-4 rounded-2xl border-0 bg-muted px-4 pt-0 pb-3"
      element :item, "relative inline-flex size-10 shrink-0 items-center justify-center rounded-full " \
                     "bg-muted bg-linear-to-t from-border to-border " \
                     "text-muted-foreground outline-none transition-colors " \
                     "focus-visible:ring-[3px] focus-visible:ring-ring/50"
      element :icon, "flex size-1/2 items-center justify-center [&_svg]:size-full"
      element :label, "pointer-events-none w-max whitespace-pre rounded-md border bg-popover px-2 py-0.5 " \
                      "text-xs text-popover-foreground"
    end
  end
end
