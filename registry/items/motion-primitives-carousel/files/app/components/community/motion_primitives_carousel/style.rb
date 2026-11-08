# frozen_string_literal: true

module Community
  module MotionPrimitivesCarousel
    # Style dictionary for the carousel: an overflow-hidden frame over a
    # flex track, round buttons wider than the frame on either side, and
    # small dots along the bottom edge.
    class Style < Poetry::Core::Style
      base "group/hover relative"

      element :viewport, "overflow-hidden"
      element :drag, "touch-pan-y select-none"
      element :grab, "cursor-grab active:cursor-grabbing"
      element :content, "flex items-center"
      element :item, "w-full min-w-0 shrink-0 grow-0 overflow-hidden"
      element :navigation, "pointer-events-none absolute top-1/2 left-[-12.5%] flex w-[125%] -translate-y-1/2 justify-between px-2"
      element :button, "pointer-events-auto h-fit w-fit rounded-full bg-background p-2 text-muted-foreground transition-opacity " \
                       "duration-300 outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50 dark:text-foreground"
      element :button_hover, "opacity-0 group-hover/hover:opacity-100 group-hover/hover:disabled:opacity-40 " \
                             "group-focus-within/hover:opacity-100 group-focus-within/hover:disabled:opacity-40"
      element :button_shown, "opacity-100 disabled:opacity-40"
      element :icon, "size-4"
      element :indicator, "absolute bottom-0 z-10 flex w-full items-center justify-center"
      element :dots, "flex space-x-2"
      element :dot, "size-2 rounded-full bg-foreground/50 transition-opacity duration-300 outline-none " \
                    "focus-visible:ring-[3px] focus-visible:ring-ring/50 data-[active]:bg-foreground"
    end
  end
end
