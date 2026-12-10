# frozen_string_literal: true

module Community
  module CultUiAnalyticsChart
    # The chart's classes: a box up to 600px wide holding the drawing at
    # its width, grid lines and the dots' outline in the theme's border
    # and card colours, and cards on the card surface. A point's card
    # fades in with its blur clearing when it shows, and lies over the
    # others while it is pointed at or focused; a dot gives way to the
    # card's ring. The entrance and the card's shadow are the item's
    # stylesheet.
    class Style < Poetry::Core::Style
      base "relative w-full max-w-[600px] select-none antialiased"

      element :svg, "block h-auto w-full overflow-visible"
      element :grid_line, "stroke-border"
      element :dot, "stroke-card transition-opacity duration-[350ms] ease-[ease] data-active:opacity-0 data-active:duration-[120ms]"
      element :hit, "cursor-pointer fill-transparent"
      element :points, "pointer-events-none absolute inset-0"
      element :point, "absolute z-10 size-[22px] -translate-x-1/2 -translate-y-1/2 rounded-full opacity-0 blur-[4px] " \
                      "transition-[opacity,filter] duration-[220ms] ease-[cubic-bezier(0.23,1,0.32,1)] " \
                      "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ring " \
                      "data-active:opacity-100 data-active:blur-[0px] data-raised:z-50"
      element :ring, "block"
      element :ring_circle, "fill-card stroke-border"
      element :card, "absolute whitespace-nowrap rounded-[10px] border bg-card px-[13px] py-[9px] " \
                     "data-[side=bottom]:-left-[13px] data-[side=bottom]:top-[26px] " \
                     "data-[side=top]:-right-[13px] data-[side=top]:bottom-[26px]"
      element :date, "text-[11px] font-medium leading-none tracking-[0.005em] text-muted-foreground tabular-nums"
      element :value, "mt-[5px] flex items-center gap-[7px]"
      element :chip, "relative rounded-[4px] px-1.5 py-[1.5px] text-[12.5px] font-semibold leading-[19px] text-foreground"
      element :tint, "absolute inset-0 size-full"
      element :label, "relative"
      element :amount, "text-[13px] font-medium leading-[19px] text-muted-foreground tabular-nums"
    end
  end
end
