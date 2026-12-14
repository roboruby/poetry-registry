# frozen_string_literal: true

module Community
  module KiboUiGantt
    # The board's classes: a scrolling grid on the secondary fill, the
    # sidebar (300px, translucent, held at the left) beside the timeline. The
    # timeline's header (60px, held at the top) runs a title row over a row
    # of column headings; the columns below are ruled at half the border's
    # strength. Each row is 36px, each card 32px: a white card with a small
    # shadow, its edges stretched by 24px handles that show a bar and the
    # edge's date on hover. Markers and today hang a rounded label from the
    # top with a 1px line down the board.
    class Style < Poetry::Core::Style
      base "group/kibo-ui-gantt relative isolate grid h-full w-full flex-none select-none overflow-auto rounded-sm " \
           "bg-secondary scroll-pt-15 outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50 " \
           "data-[sidebar]:grid-cols-[300px_1fr] data-[sidebar]:scroll-pl-[300px]"

      element :sidebar, "sticky left-0 z-30 h-max min-h-full overflow-clip border-r border-border/50 bg-background/90 " \
                        "backdrop-blur-md"
      element :sidebar_header, "sticky top-0 z-10 flex h-15 shrink-0 items-end justify-between gap-2.5 border-b " \
                               "border-border/50 p-2.5 text-xs font-medium text-muted-foreground backdrop-blur-sm"
      element :sidebar_issues, "flex-1 truncate text-left"
      element :sidebar_duration, "shrink-0"
      element :sidebar_groups, "space-y-4"
      element :group_name, "h-9 w-full truncate p-2.5 text-left text-xs font-medium text-muted-foreground"
      element :group_items, "divide-y divide-border/50"
      element :sidebar_item, "relative flex h-9 w-full items-center gap-2.5 p-2.5 text-xs outline-none hover:bg-secondary " \
                     "focus-visible:bg-secondary focus-visible:ring-[3px] focus-visible:ring-inset " \
                     "focus-visible:ring-ring/50"
      element :dot, "block h-2 w-2 shrink-0 rounded-full"
      element :item_name, "min-w-0 flex-1 truncate text-left font-medium"
      element :item_duration, "shrink-0 whitespace-nowrap text-muted-foreground"

      element :timeline, "relative flex min-h-full w-max flex-none flex-col overflow-clip"
      element :header, "sticky top-0 z-20 flex h-15 shrink-0 -space-x-px divide-x divide-border/50 backdrop-blur-sm"
      element :block, "grid h-15 shrink-0"
      element :title, "sticky left-0 inline-flex whitespace-nowrap px-3 py-2 text-xs text-muted-foreground " \
                      "group-data-[sidebar]/kibo-ui-gantt:left-[300px]"
      element :cells, "flex"
      element :cell, "w-(--kibo-ui-gantt-column-width) shrink-0 border-b border-border/50 py-1 text-center text-xs"
      element :day, "flex items-center justify-center gap-1"
      element :weekday, "text-muted-foreground"

      element :body, "relative flex-1"
      element :columns, "absolute inset-0 flex -space-x-px divide-x divide-border/50"
      element :column_block, "flex h-full shrink-0 divide-x divide-border/50"
      element :column, "h-full w-(--kibo-ui-gantt-column-width) shrink-0 data-[secondary]:bg-secondary"
      element :adder, "absolute top-0 left-0 w-(--kibo-ui-gantt-column-width) px-0.5"
      element :adder_button, "flex w-full items-center justify-center rounded-md border border-dashed p-2 outline-none " \
                             "focus-visible:ring-[3px] focus-visible:ring-ring/50"
      element :adder_icon, "pointer-events-none size-4 select-none text-muted-foreground"
      element :features, "pointer-events-none relative space-y-4"
      element :group, "pt-9"
      element :row, "relative h-9"
      element :feature, "pointer-events-auto absolute top-0.5 h-8 data-[dragging]:z-10"

      element :handle_start, "group/handle absolute inset-y-0 -left-2.5 z-[3] w-6 cursor-col-resize touch-none rounded-md " \
                             "outline-none"
      element :handle_end, "group/handle absolute inset-y-0 -right-2.5 z-[3] w-6 cursor-col-resize touch-none rounded-md " \
                           "outline-none"
      element :grip_start, "absolute top-1/2 left-2.5 h-[80%] w-1 -translate-y-1/2 rounded-sm bg-muted-foreground opacity-0 " \
                           "transition-all group-hover/handle:left-0 group-hover/handle:opacity-100 " \
                           "group-data-[dragging]/handle:left-0 group-data-[dragging]/handle:opacity-100 " \
                           "motion-reduce:transition-none"
      element :grip_end, "absolute top-1/2 right-2.5 h-[80%] w-1 -translate-y-1/2 rounded-sm bg-muted-foreground opacity-0 " \
                         "transition-all group-hover/handle:right-0 group-hover/handle:opacity-100 " \
                         "group-data-[dragging]/handle:right-0 group-data-[dragging]/handle:opacity-100 " \
                         "motion-reduce:transition-none"
      element :handle_date, "absolute top-10 hidden -translate-x-1/2 whitespace-nowrap rounded-lg border border-border/50 " \
                            "bg-background/90 px-2 py-1 text-xs text-foreground backdrop-blur-lg " \
                            "group-hover/handle:block group-data-[dragging]/handle:block"

      element :menu_root, "block h-full w-full"
      element :menu_trigger, "block h-full w-full"
      element :card, "h-full w-full gap-0 rounded-md bg-background p-0 text-xs shadow-sm " \
                     "has-focus-visible:ring-[3px] has-focus-visible:ring-ring/50"
      element :card_content, "h-full min-w-0 p-0"
      element :feature_button, "flex h-full w-full min-w-0 items-center justify-between gap-2 rounded-md p-2 text-left " \
                     "outline-none data-[dragging]:cursor-grabbing"
      element :name, "min-w-0 flex-1 truncate text-xs"
      element :avatar, "size-4"

      element :marker, "pointer-events-none absolute top-0 z-20 flex h-full w-0 select-none flex-col items-center " \
                       "justify-center overflow-visible"
      element :marker_hold, "pointer-events-auto sticky top-0 shrink-0"
      element :marker_label, "group/marker flex select-auto flex-col flex-nowrap items-center justify-center whitespace-nowrap " \
                             "rounded-b-md px-2 py-1 text-xs outline-none focus-visible:ring-[3px] " \
                             "focus-visible:ring-ring/50"
      element :marker_tint, "bg-card text-foreground"
      element :marker_date, "max-h-0 overflow-hidden opacity-80 transition-all group-hover/marker:max-h-8 " \
                            "group-focus-visible/marker:max-h-8 motion-reduce:transition-none"
      element :marker_line, "h-full w-px"

      element :creator, "pointer-events-none absolute top-0 left-0 z-20 h-full w-full select-none overflow-visible"
      element :creator_hold, "pointer-events-auto sticky top-6 z-20 -ml-2 flex w-4 flex-col items-center justify-center " \
                             "gap-1 overflow-visible opacity-0 hover:opacity-100 focus-within:opacity-100"
      element :creator_button, "z-50 inline-flex size-4 items-center justify-center rounded-full bg-card outline-none " \
                               "focus-visible:ring-[3px] focus-visible:ring-ring/50"
      element :creator_icon, "size-3 text-muted-foreground"
      element :creator_date, "whitespace-nowrap rounded-full border border-border/50 bg-background/90 px-2 py-1 text-xs " \
                             "text-foreground backdrop-blur-lg"
      element :sr_only, "sr-only"
    end
  end
end
