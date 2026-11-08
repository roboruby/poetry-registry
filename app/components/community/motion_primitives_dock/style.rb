# frozen_string_literal: true

module Community
  module MotionPrimitivesDock
    # Style dictionary for the dock: a sideways scroller with room above
    # for the swell, a 64px muted panel with its items at the bottom, round
    # 40px items in the border tone with a 20px icon, and a small bordered
    # label (its placement and reveal live in the item's stylesheet).
    class Style < Poetry::Core::Style
      base "mx-2 flex max-w-full items-end overflow-x-auto pt-12 [scrollbar-width:none]"

      element :panel, "mx-auto h-16 shrink-0 items-end gap-4 rounded-2xl border-0 bg-muted px-4 pt-0 pb-3"
      element :item, "relative inline-flex size-10 shrink-0 items-center justify-center rounded-full bg-border " \
                     "text-muted-foreground outline-none transition-colors " \
                     "focus-visible:ring-[3px] focus-visible:ring-ring/50"
      element :icon, "flex size-5 items-center justify-center [&_svg]:size-full"
      element :label, "pointer-events-none w-max whitespace-pre rounded-md border bg-popover px-2 py-0.5 " \
                      "text-xs text-popover-foreground"
    end
  end
end
