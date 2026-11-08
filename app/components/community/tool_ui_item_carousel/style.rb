# frozen_string_literal: true

module Community
  module ToolUiItemCarousel
    # Style dictionary for the item carousel: a bordered panel holding a
    # scroll-snap row of compact cards, with frosted edge buttons that
    # fade and grow in while there is more to scroll.
    class Style < Poetry::Core::Style
      base "@container relative isolate w-full min-w-0 gap-0 overflow-hidden rounded-2xl border bg-background p-0"

      element :header, "px-4 pt-4 pb-1"
      element :title, "text-[15px] leading-tight font-semibold tracking-tight"
      element :description, "mt-1 text-sm leading-snug text-muted-foreground"
      element :stage, "group relative"
      element :viewport, "grid auto-cols-max grid-flow-col gap-4 overflow-x-auto overscroll-x-contain scroll-px-4 p-4 snap-x snap-mandatory"
      element :item, "flex snap-start snap-always"
      element :card, "group @container/card relative flex w-52 min-w-48 flex-col gap-0 self-stretch overflow-clip rounded-md p-0 py-0 " \
                     "touch-manipulation @lg:w-56"
      element :card_interactive, "cursor-pointer hover:shadow"
      element :card_body, "flex flex-1 flex-col gap-0 p-0 px-0"
      element :open, "absolute inset-0 z-10 cursor-pointer touch-manipulation rounded-md focus-visible:ring-2 focus-visible:ring-ring " \
                     "focus-visible:ring-offset-2 focus-visible:ring-offset-background focus-visible:outline-none"
      element :media, "relative aspect-square w-full overflow-hidden bg-muted"
      element :image, "h-full w-full object-cover transition-transform duration-200 motion-reduce:transition-none"
      element :swatch, "h-full w-full transition-transform duration-200 motion-reduce:transition-none"
      element :zoom, "group-hover:scale-105"
      element :text, "flex flex-1 flex-col gap-1 p-3"
      element :copy, "flex flex-col gap-1"
      element :name, "line-clamp-2 text-sm leading-tight font-medium"
      element :subtitle, "line-clamp-1 text-sm text-muted-foreground"
      element :actions, "relative z-20 mt-auto flex flex-col-reverse gap-2 pt-2 @[176px]/card:flex-row"
      element :action, "min-h-11 w-full px-3 md:min-h-8 @[176px]/card:h-8 @[176px]/card:w-auto @[176px]/card:flex-1"
      element :nav, "pointer-events-none absolute inset-y-0 z-20 my-auto hidden h-[6cqh] min-h-[50px] scale-90 rounded-2xl border-none " \
                    "bg-background/60 opacity-0 backdrop-blur-lg transition-[opacity,scale] duration-250 ease-[cubic-bezier(0.16,1,0.3,1)] " \
                    "motion-reduce:transition-none @md:flex data-visible:pointer-events-auto data-visible:scale-100 data-visible:opacity-100"
      element :previous, "left-1.5"
      element :next, "right-1.5"
      element :empty, "flex h-48 items-center justify-center"
      element :empty_text, "text-sm text-muted-foreground"
    end
  end
end
