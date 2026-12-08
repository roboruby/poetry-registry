# frozen_string_literal: true

module Community
  module MapcnChoropleth
    # Style dictionary for the choropleth: a card-coloured box the map
    # fills, mapcn's control group (bordered, stacked icon buttons) at the
    # bottom right, a popover tooltip 12px off the pointer (above it unless
    # an edge leaves no room; the controller places it), and a
    # legend card at the bottom left with the ramp as a pill gradient.
    class Style < Poetry::Core::Style
      base "relative h-full w-full min-w-0 overflow-hidden bg-card text-foreground"

      element :map, "absolute! inset-0"
      element :controls, "absolute right-2 bottom-2 z-10 flex flex-col gap-1.5"
      element :control_group, "flex flex-col overflow-hidden rounded-md border bg-background shadow-sm " \
                              "[&>button:not(:last-child)]:border-b"
      element :zoom_in, "flex size-8 items-center justify-center transition-colors first:rounded-t-md last:rounded-b-md " \
                        "hover:bg-accent dark:hover:bg-accent/40 focus-visible:ring-2 focus-visible:ring-ring " \
                        "focus-visible:outline-none focus-visible:ring-inset"
      element :zoom_out, "flex size-8 items-center justify-center transition-colors first:rounded-t-md last:rounded-b-md " \
                         "hover:bg-accent dark:hover:bg-accent/40 focus-visible:ring-2 focus-visible:ring-ring " \
                         "focus-visible:outline-none focus-visible:ring-inset"
      element :control_icon, "size-4"
      element :tooltip, "pointer-events-none absolute top-0 left-0 z-20 max-w-62 rounded-md border bg-popover p-2 " \
                        "text-popover-foreground shadow-md"
      element :tooltip_name, "text-xs font-medium"
      element :tooltip_row, "flex items-center justify-between gap-4 pt-1"
      element :tooltip_label, "flex items-center gap-1.5 text-[11px] text-muted-foreground"
      element :swatch, "size-2 rounded-full"
      element :tooltip_value, "text-xs font-semibold text-foreground tabular-nums"
      element :legend, "absolute bottom-4 left-4 z-10 rounded-lg border bg-card px-3 py-2.5 backdrop-blur-sm"
      element :legend_title, "text-xs font-medium text-foreground"
      element :legend_ramp, "mt-2 h-2 w-40 rounded-full"
      element :legend_labels, "flex items-center justify-between pt-1.5 text-[10px] text-muted-foreground"
      element :list, "sr-only"
    end
  end
end
