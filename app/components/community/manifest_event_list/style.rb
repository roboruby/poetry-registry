# frozen_string_literal: true

module Community
  module ManifestEventList
    # Style dictionary for the event list: stacked and gridded cards, a
    # carousel whose slides take the full, half or third width by
    # breakpoint, and the fullwidth split of a list column (with its filter
    # panel sliding over it) beside the map.
    class Style < Poetry::Core::Style
      base "w-full min-w-0"

      element :list, "space-y-3"
      element :grid, "space-y-4"
      element :carousel, "relative"
      element :fullwidth, "flex h-full min-h-[600px] bg-background"

      element :heading, "text-lg font-semibold"
      element :list_heading, "mb-4"
      element :grid_cards, "grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3"

      element :viewport, "overflow-hidden rounded-lg"
      element :track, "flex transition-transform duration-300 ease-out motion-reduce:transition-none"
      element :slide, "w-full shrink-0 px-0.5 md:w-1/2 md:px-1.5 lg:w-1/3"
      element :carousel_foot, "mt-3 flex items-center justify-between px-2"
      element :dot, "h-1.5 w-1.5 cursor-pointer rounded-full bg-muted-foreground/30 transition-all outline-none " \
                    "focus-visible:ring-2 focus-visible:ring-ring data-[active=true]:w-4 data-[active=true]:bg-foreground motion-reduce:transition-none"

      element :list_column, "relative flex w-full shrink-0 flex-col border-r md:w-[50%] lg:w-[45%] xl:w-[40%] xl:max-w-[720px]"
      element :map_column, "relative hidden min-w-0 flex-1 md:flex"
      element :placeholder, "absolute inset-0"
      element :header, "flex items-center justify-between gap-3 border-b px-4 py-3"
      element :count_badge, "rounded-full bg-primary px-1.5 py-0.5 text-xs text-primary-foreground"
      element :draft_badge, "rounded-full bg-primary px-2 py-0.5 text-xs text-primary-foreground"
      element :scroller, "flex-1 overflow-y-auto"
      element :row, "flex w-full cursor-pointer gap-3 border-b p-3 text-left text-foreground no-underline transition-colors outline-none " \
                    "focus-visible:bg-accent data-[selected=true]:bg-accent"
      element :thumb, "h-20 w-20 shrink-0 overflow-hidden rounded-md bg-muted"
      element :row_meta, "mt-0.5 line-clamp-1 block text-xs text-muted-foreground"
      element :row_title, "mt-1 line-clamp-1 block text-sm font-medium"
      element :empty, "flex h-full flex-col items-center justify-center p-8 text-center"

      element :backdrop, "pointer-events-none absolute inset-0 z-10 bg-background/60 opacity-0 backdrop-blur-[2px] transition-opacity duration-300 " \
                         "data-[open=true]:pointer-events-auto data-[open=true]:opacity-100 motion-reduce:transition-none"
      element :panel, "pointer-events-none absolute inset-0 z-20 flex -translate-x-4 flex-col bg-background opacity-0 transition-all duration-300 ease-out " \
                      "data-[open=true]:pointer-events-auto data-[open=true]:translate-x-0 data-[open=true]:opacity-100 motion-reduce:transition-none"
      element :section_toggle, "flex w-full items-center justify-between py-4 text-sm font-medium transition-colors hover:text-foreground/80"
      element :chevron, "size-4 text-muted-foreground transition-transform duration-200 group-aria-expanded/toggle:rotate-180 motion-reduce:transition-none"
      element :section_body, "grid grid-rows-[0fr] opacity-0 transition-all duration-200 ease-out data-[open=true]:grid-rows-[1fr] " \
                             "data-[open=true]:opacity-100 motion-reduce:transition-none"
      element :more, "mt-1 text-xs text-primary transition-colors hover:text-primary/80"

      element :pin, "group/pin block cursor-pointer text-foreground outline-none focus-visible:ring-2 focus-visible:ring-ring rounded-full"
      element :pin_ring, "stroke-transparent group-data-[selected=true]/pin:stroke-muted-foreground"
    end
  end
end
