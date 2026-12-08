# frozen_string_literal: true

module Community
  module ToolUiGeoMap
    # Style dictionary for the map: a bordered 320 px frame on the muted
    # canvas (the background in dark) that the mapcn_map fills, a dark
    # tooltip and a glassy popup above each marker, the title card top left
    # and the zoom bar top right.
    class Style < Poetry::Core::Style
      base "w-full min-w-0"

      element :frame, "relative h-[320px] w-full overflow-hidden rounded-lg border bg-muted dark:bg-background"
      element :marker, "group absolute size-0 data-[open]:z-30 hover:z-20 focus-within:z-20"
      element :pin, "absolute top-0 left-0 flex -translate-x-1/2 -translate-y-1/2 cursor-pointer items-center justify-center " \
                    "rounded-full outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background"
      element :dot, "block rounded-full border-2 opacity-95"
      element :emoji, "flex items-center justify-center rounded-full border leading-none shadow-sm"
      element :image, "block overflow-hidden border bg-card shadow-sm"
      element :image_tag, "block size-full object-cover"
      element :tooltip, "pointer-events-none absolute bottom-[calc(var(--tool-ui-geo-map-half)+8px)] left-0 -translate-x-1/2 " \
                        "w-max max-w-48 rounded-[calc(var(--radius)-2px)] bg-foreground px-2.5 py-1.5 text-xs leading-tight font-medium " \
                        "text-background shadow-lg transition-opacity duration-150 motion-reduce:transition-none " \
                        "after:absolute after:top-full after:left-1/2 after:-translate-x-1/2 after:border-4 after:border-transparent " \
                        "after:border-t-foreground group-data-[open]:hidden"
      element :tooltip_hover, "opacity-0 group-hover:opacity-100 group-focus-within:opacity-100"
      # A route's line is drawn on the canvas, so the controller marks the
      # hover on its overlay.
      element :route_tooltip_hover, "opacity-0 group-data-[hover]:opacity-100"
      # The original's cluster: a primary disc ringed in the background,
      # 34, 38 or 42 px across by its count.
      element :cluster, "absolute top-0 left-0 flex size-[34px] -translate-x-1/2 -translate-y-1/2 cursor-pointer items-center justify-center " \
                        "rounded-full border-2 border-background bg-primary text-xs leading-none font-bold text-primary-foreground " \
                        "shadow-[0_2px_6px_color-mix(in_oklab,var(--foreground)_25%,transparent)] outline-none " \
                        "focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background " \
                        "data-[size=md]:size-[38px] data-[size=lg]:size-[42px]"
      element :popup, "absolute bottom-[calc(var(--tool-ui-geo-map-half)+12px)] left-0 z-10 w-max max-w-72 -translate-x-1/2 " \
                      "cursor-auto rounded-[calc(var(--radius)+2px)] border bg-popover/95 py-2.5 pr-8 pl-3 text-popover-foreground " \
                      "shadow-xl backdrop-blur-sm"
      element :popup_body, "flex flex-col gap-0.5"
      element :popup_label, "text-sm leading-tight font-semibold tracking-tight text-foreground"
      element :popup_description, "text-xs leading-relaxed text-muted-foreground"
      element :popup_close, "absolute top-1 right-1"
      element :header, "pointer-events-none absolute top-3 left-3 z-40 max-w-[min(75%,22rem)] rounded-lg border border-border/70 " \
                       "bg-background/70 px-3 py-2 shadow-sm backdrop-blur-md"
      element :header_title, "text-sm leading-tight font-semibold text-foreground"
      element :header_description, "mt-1 text-xs leading-snug text-muted-foreground"
      element :zoom, "absolute top-3 right-3 z-40 flex flex-col overflow-hidden rounded-lg border bg-background/80 shadow-xs backdrop-blur-sm"
      element :zoom_button, "flex size-9 items-center justify-center text-foreground transition-colors hover:bg-accent " \
                            "hover:text-accent-foreground focus-visible:relative focus-visible:outline-2 focus-visible:outline-ring " \
                            "disabled:pointer-events-none disabled:opacity-50 [&+&]:border-t"
    end
  end
end
