# frozen_string_literal: true

module Community
  module ManifestMapCarousel
    # Style dictionary for the map carousel: a rounded map box with cards
    # floating over its foot (inline), or a 380px list column beside the
    # map (fullscreen); white price pills that turn to the foreground
    # colour when picked; a filter panel that slides in over the list.
    class Style < Poetry::Core::Style
      base "relative w-full min-w-0"

      element :inline, "overflow-hidden rounded-xl border bg-card"
      element :fullscreen, "flex h-full min-h-[600px] bg-background"
      element :expand, "absolute top-3 right-3 z-30"
      element :expand_button, "bg-background/90 shadow-md backdrop-blur-sm"
      element :carousel_wrap, "absolute inset-x-0 bottom-0 z-20"
      element :carousel, "flex cursor-grab gap-3 overflow-x-auto p-3 select-none [scrollbar-width:none] [&::-webkit-scrollbar]:hidden data-[dragging=true]:cursor-grabbing"
      element :card, "relative flex max-w-[300px] min-w-[300px] shrink-0 cursor-pointer gap-3 rounded-xl border bg-card p-2 text-left " \
                     "shadow-[0_4px_20px_rgba(0,0,0,0.08)] transition-all select-none outline-none hover:border-foreground/30 " \
                     "focus-visible:ring-2 focus-visible:ring-ring data-[selected=true]:border-foreground data-[selected=true]:ring-1 " \
                     "data-[selected=true]:ring-foreground"
      element :rating, "rounded-md bg-success px-1.5 py-0.5 text-[10px] font-bold text-background"
      element :card_rating, "absolute top-2 right-2"
      element :card_image, "pointer-events-none h-20 w-24 shrink-0 rounded-lg object-cover"
      element :card_body, "pointer-events-none flex min-w-0 flex-1 flex-col justify-center"
      element :card_name, "block truncate pr-8 text-sm leading-tight font-medium"
      element :card_subtitle, "block truncate text-xs text-muted-foreground"
      element :marker, "inline-block cursor-pointer rounded-lg bg-background px-2 py-1 " \
                       "text-xs font-semibold whitespace-nowrap text-foreground shadow-[0_2px_8px_rgba(0,0,0,0.15),0_1px_3px_rgba(0,0,0,0.1)] " \
                       "outline-none focus-visible:ring-2 focus-visible:ring-ring data-[selected=true]:bg-foreground data-[selected=true]:text-background"
      element :list_column, "relative flex w-[380px] shrink-0 flex-col border-r"
      element :header, "flex items-center justify-between gap-3 border-b px-4 py-3"
      element :count_badge, "rounded-full bg-primary px-1.5 py-0.5 text-xs text-primary-foreground"
      element :list, "flex-1 overflow-y-auto"
      element :row, "flex w-full cursor-pointer gap-3 border-b p-3 text-left transition-colors outline-none focus-visible:bg-accent data-[selected=true]:bg-accent"
      element :row_image, "h-20 w-20 shrink-0 overflow-hidden rounded-md bg-muted"
      element :empty, "flex h-full flex-col items-center justify-center p-8 text-center"
      element :backdrop, "absolute inset-0 z-10 bg-background/60 opacity-0 backdrop-blur-[2px] transition-opacity duration-300 pointer-events-none " \
                         "data-[open=true]:pointer-events-auto data-[open=true]:opacity-100 motion-reduce:transition-none"
      element :panel, "absolute inset-0 z-20 flex -translate-x-4 flex-col bg-background opacity-0 transition-all duration-300 ease-out pointer-events-none " \
                      "data-[open=true]:pointer-events-auto data-[open=true]:translate-x-0 data-[open=true]:opacity-100 motion-reduce:transition-none"
      element :section_toggle, "flex w-full items-center justify-between py-4 text-sm font-medium transition-colors hover:text-foreground/80"
      element :chevron, "size-4 text-muted-foreground transition-transform duration-200 group-aria-expanded/toggle:rotate-180 motion-reduce:transition-none"
      element :section_body, "grid grid-rows-[0fr] opacity-0 transition-all duration-200 ease-out data-[open=true]:grid-rows-[1fr] data-[open=true]:opacity-100 motion-reduce:transition-none"
    end
  end
end
