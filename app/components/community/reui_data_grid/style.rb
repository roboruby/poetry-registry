# frozen_string_literal: true

module Community
  module ReuiDataGrid
    # The grid's classes, as the original sets them. The table is a plain
    # <table> with separated borders: rules ride the cells (border-b on a
    # body cell, border-e with cell_border:), so rounded rows, stripes and
    # the hover wash paint whole rows. Each layout option adds the classes
    # the original adds for it; the long rules for pinned columns, tree
    # indents and the resize line live in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "w-full"

      # The parts around the table.
      element :container, "relative w-full overflow-hidden"
      element :scroll_area, "relative w-full"
      element :toolbar, "flex flex-wrap items-center gap-2.5"
      element :table_viewport, "relative min-w-full align-top"

      # The table: a fixed layout spreads the columns' sizes over the width;
      # an auto layout sizes them by their content.
      element :table, "w-full min-w-full border-separate border-spacing-0 text-left align-middle text-sm " \
                      "font-normal text-foreground caption-bottom rtl:text-right " \
                      "in-data-[slot=card]:[--reui-data-grid-card-surface:var(--card)] " \
                      "rtl:[--reui-data-grid-dir:-1]"
      element :table_fixed, "table-fixed"
      element :table_auto, "table-auto"

      # The head.
      element :header, ""
      element :header_sticky, "sticky top-0 z-40 bg-background/90 backdrop-blur-xs"
      element :head_row, ""
      element :head_row_border, "[&>th]:border-b"
      element :head_row_cell_border, "*:last:border-e-0"
      element :head_row_plain, "bg-transparent"
      element :head, "relative h-10 text-left align-middle font-medium text-foreground rtl:text-right " \
                     "[&:has([role=checkbox])]:pe-0"
      element :head_spacing, "px-3"
      element :head_spacing_dense, "h-8 px-2"
      element :head_background, "bg-muted"
      element :cell_border, "border-e"
      element :cell_border_off, "data-last-center:border-e-0"
      element :head_resizable, "overflow-visible"
      element :head_resizable_last, "data-last:pe-8"
      element :fill_head, "p-0"
      element :fill_head_background, "bg-muted"

      # The body.
      element :spacer, "h-2"
      element :body, ""
      element :body_rounded, "[&_td:first-child]:rounded-s-lg [&_td:last-child]:rounded-e-lg"
      element :row, "hover:bg-muted/40 " \
                    "has-[[data-slot=reui-data-grid-row-select][aria-checked=true]]:bg-muted/50"
      element :row_border, "[&:not(:last-child)>td]:border-b"
      element :row_border_tree, "[&:not(:has(~tr:not([hidden])))>td]:border-b-0"
      element :row_cell_border, "*:last:border-e-0 [&:not(:last-child)>td]:border-b"
      element :row_striped, "odd:bg-muted/90 odd:hover:bg-muted hover:bg-transparent"
      element :cell, "align-middle"
      element :cell_spacing, "px-3 py-2"
      element :cell_spacing_dense, "px-2 py-1.5"
      element :cell_truncate, "truncate"
      element :fill_cell, "p-0"
      element :empty_cell, "py-6 text-center text-sm text-muted-foreground"
      element :empty, "sticky start-0"
      element :spinner_cell, "p-8"
      element :spinner_box, "flex items-center justify-center gap-3 text-muted-foreground"
      element :spinner, "size-5 motion-reduce:animate-none"
      element :skeleton_row, "hover:bg-muted/40"
      element :expanded_row, ""

      # The foot.
      element :foot, ""
      element :foot_border, "[&>tr:first-child>td]:border-t"
      element :foot_row, ""
      element :foot_row_background, "bg-muted/40 dark:bg-[color:var(--reui-data-grid-surface,var(--reui-data-grid-card-surface,var(--background)))]"
      element :foot_row_border, "[&:not(:last-child)>td]:border-b"
      element :foot_cell, "align-middle font-medium text-secondary-foreground/80"

      # The column header: a label, a sort button, or a menu button.
      element :column_header, "-ms-2 flex h-full items-center"
      element :column_header_menu, "-ms-2 flex h-full items-center justify-between gap-1.5"
      element :column_label, "inline-flex h-full items-center gap-1.5 text-[0.8125rem] leading-[calc(1.125/0.8125)] " \
                             "font-normal text-secondary-foreground/80 [&_svg]:size-3.5 [&_svg]:opacity-60"
      element :column_button, "h-6 rounded-md px-2 font-normal text-secondary-foreground/80 hover:bg-secondary " \
                              "hover:text-foreground data-popup-open:bg-secondary data-popup-open:text-foreground"
      element :sort_icon, "size-3.25"
      element :sort_icon_idle, "mt-px size-3.25"
      element :menu_icon, "size-3.5"
      element :menu_text, "grow"
      element :menu_content, "w-40"
      element :menu_check, "hidden size-4 text-primary in-data-pin-active:block"
      element :menu_check_on, "size-4 text-primary"
      element :unpin, "-me-1 hidden min-w-7 shrink-[999] in-data-pinned:flex"
      element :unpin_button, "size-7 rounded-md"
      element :unpin_icon, "size-3.5 opacity-50"

      # The resize handle on a header's end edge, its resting line the
      # border colour, primary while it drags or has focus.
      element :resize_handle, "absolute top-0 z-10 flex h-full w-5 cursor-col-resize touch-none select-none " \
                              "outline-none before:absolute before:inset-y-0 before:w-px before:bg-border " \
                              "data-resizing:before:w-0.5 data-resizing:before:bg-primary " \
                              "focus-visible:before:w-0.5 focus-visible:before:bg-primary"
      element :resize_handle_place, "-end-2 justify-center before:end-2 in-data-last:end-0 in-data-last:justify-end " \
                                    "in-data-last:before:end-0 in-data-last:before:hidden " \
                                    "data-resizing:before:block! focus-visible:before:block!"
      element :resize_handle_quiet, "before:hidden"

      # Rows that select and rows that open.
      element :row_select, "align-[inherit]"
      element :select_all, "align-[inherit]"
      element :row_expand, "inline-flex shrink-0 items-center align-middle"
      element :row_expand_button, "inline-flex size-7 items-center justify-center rounded-md text-muted-foreground " \
                                  "transition-colors outline-none hover:text-foreground " \
                                  "focus-visible:ring-[3px] focus-visible:ring-ring/50"
      element :row_expand_button_dense, "size-6"
      element :row_expand_icon, "size-4 transition-transform duration-200 motion-reduce:transition-none " \
                                "in-aria-[expanded=false]:-rotate-90 rtl:in-aria-[expanded=false]:rotate-90"
      element :row_expand_leaf, "w-2 shrink-0"

      # The pagination row: rows per page, then the range and the pages.
      element :pagination, "flex grow flex-col flex-wrap items-center justify-between gap-2.5 py-2.5 " \
                           "sm:flex-row sm:py-0"
      element :page_size, "order-2 flex flex-wrap items-center gap-x-2.5 pb-2.5 sm:order-1 sm:pb-0"
      element :page_size_label, "text-sm text-muted-foreground"
      element :page_size_trigger, "w-fit min-w-16"
      element :page_size_content, "min-w-(--radix-select-trigger-width)"
      element :page_nav, "order-1 flex flex-col items-center justify-center gap-2.5 pt-2.5 sm:order-2 " \
                         "sm:flex-row sm:justify-end sm:pt-0"
      element :page_info, "order-2 text-sm text-nowrap text-muted-foreground sm:order-1"
      element :pages, "order-1 flex flex-wrap items-center justify-center gap-1 sm:flex-nowrap"
      element :page_arrow, "p-0 text-sm rtl:rotate-180"
      element :page_arrow_icon, "size-4"
      element :page_button, "min-w-8 px-1.5 text-sm text-muted-foreground"
      element :page_button_current, "min-w-8 bg-accent px-1.5 text-sm text-accent-foreground"
      element :page_ellipsis, "p-0 text-sm"
      element :page_size_skeleton, "h-8 w-44"
      element :page_info_skeleton, "h-8 w-60"
    end
  end
end
