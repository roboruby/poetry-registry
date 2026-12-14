# frozen_string_literal: true

module Community
  module ReuiFilters
    # The filters' classes, as the original sets them. The chip row is a
    # wrapping flex row; a chip is a button group of text segments (the
    # field, the condition, the value) and an outline kebab, on the
    # background in light and the input tint in dark. The advanced
    # builder lays each condition out as a combinator column, three cells
    # that ask for their width through --filter-field-width,
    # --filter-operator-width and --filter-value-width, and a trailing
    # grip and kebab; a nested group is a muted card with an inset ring.
    class Style < Poetry::Core::Style
      base "group/filters min-w-0"

      element :bar, "flex min-w-0 flex-wrap items-center gap-2 data-[size=sm]:gap-1.5"
      element :toolbar, "flex min-w-0 flex-wrap items-center gap-2 empty:hidden data-[size=sm]:gap-1.5"
      element :chip, "max-w-full"
      element :segment, "flex min-w-0 items-center gap-1.5 border-y border-e bg-background px-2.5 text-sm " \
                        "font-medium whitespace-nowrap shadow-xs dark:bg-input/30 [&_svg]:pointer-events-none " \
                        "[&_svg:not([class*='size-'])]:size-4"
      element :field, "cursor-default rounded-s-md border-s"
      element :operator, "cursor-default text-muted-foreground outline-none hover:bg-accent " \
                         "focus-visible:relative focus-visible:z-10 focus-visible:border-ring " \
                         "focus-visible:ring-3 focus-visible:ring-ring/50 data-incomplete:text-foreground"
      element :value, "cursor-default outline-none hover:bg-accent focus-visible:relative focus-visible:z-10 " \
                      "focus-visible:border-ring focus-visible:ring-3 focus-visible:ring-ring/50 " \
                      "data-empty:text-muted-foreground"
      element :kebab, "bg-background dark:bg-input/30"
      element :path, "flex min-w-0 items-center"
      element :separator, "mx-[3px] inline-block size-3 shrink-0 self-center text-muted-foreground"
      element :ellipsis, "shrink-0 self-center text-muted-foreground"
      element :display, "flex min-w-0 items-center gap-1.5"
      element :count, "text-xs text-muted-foreground tabular-nums"
      element :stack, "flex items-center"
      element :add, "transition-[color,background-color,border-color,box-shadow] " \
                    "group-data-[compact]/filters:w-9 group-data-[compact]/filters:px-0 " \
                    "group-data-[compact]/filters:[&_[data-slot=reui-filters-add-text]]:hidden"
      element :add_sm, "transition-[color,background-color,border-color,box-shadow] " \
                       "group-data-[compact]/filters:w-8 group-data-[compact]/filters:px-0 " \
                       "group-data-[compact]/filters:[&_[data-slot=reui-filters-add-text]]:hidden"
      element :clear, "ms-auto"
      element :picker_panel, "w-auto min-w-56 gap-0 p-0 transition-none"
      element :editor_panel, "w-auto min-w-0 gap-0 p-0 transition-none"
      element :menu_panel, "w-max min-w-32 max-w-[min(24rem,calc(100vw-2rem))] " \
                           "[&_[data-slot=dropdown-menu-item]]:min-w-0"
      element :menu_label, "min-w-0 truncate"
      element :status, "sr-only"
      element :templates, ""

      # The advanced builder.
      element :advanced_trigger_count, "rounded-sm bg-muted px-1.5 text-xs text-muted-foreground tabular-nums"
      element :advanced_panel_popover, "w-[42rem] max-w-[95vw] gap-0 p-0 transition-none"
      element :panel, "flex w-full min-w-0 flex-col gap-2 py-(--filter-panel-pad) " \
                      "data-[mode=popover]:[--filter-panel-pad:0.75rem] data-[mode=inline]:[--filter-panel-pad:0px]"
      element :body, "@container/track -my-[3px] flex min-w-0 flex-col gap-3 overflow-x-auto " \
                     "px-[calc(var(--filter-panel-pad)+3px)] py-[3px] *:min-w-[22rem]"
      element :row, "group/row relative flex items-center gap-1.5 rounded-md " \
                    "data-dragging:opacity-60 data-drop-edge:after:absolute data-drop-edge:after:start-0 " \
                    "data-drop-edge:after:end-1 data-drop-edge:after:z-10 data-drop-edge:after:h-0.5 " \
                    "data-drop-edge:after:rounded-full data-drop-edge:after:bg-primary " \
                    "data-[drop-edge=before]:after:bottom-full data-[drop-edge=before]:after:mb-[5px] " \
                    "data-[drop-edge=after]:after:top-full data-[drop-edge=after]:after:mt-[5px]"
      element :group_row, "relative flex flex-wrap items-center gap-1.5 rounded-md data-dragging:opacity-60 " \
                          "data-drop-edge:after:absolute data-drop-edge:after:start-0 data-drop-edge:after:end-1 " \
                          "data-drop-edge:after:z-10 data-drop-edge:after:h-0.5 data-drop-edge:after:rounded-full " \
                          "data-drop-edge:after:bg-primary data-[drop-edge=before]:after:bottom-full " \
                          "data-[drop-edge=before]:after:mb-[5px] data-[drop-edge=after]:after:top-full " \
                          "data-[drop-edge=after]:after:mt-[5px]"
      element :combinator, "@container/cell me-1.5 flex w-16 min-w-0 shrink-0 grow-0 items-center justify-center"
      element :group_combinator, "@container/cell me-1.5 flex w-16 min-w-0 shrink-0 grow-0 items-center " \
                                 "justify-center @max-[26rem]/track:w-full"
      element :combinator_text, "w-full truncate px-1 text-center text-sm text-muted-foreground"
      element :combinator_toggle, "relative w-full min-w-0 justify-center px-1.5 font-normal"
      element :content_band, "flex min-w-0 flex-1 items-center gap-1.5"
      element :cell_box, "@container/cell flex min-w-0 shrink grow-0"
      element :field_cell, "min-w-12 basis-[var(--filter-field-width,11rem)]"
      element :operator_cell, "min-w-10 basis-[var(--filter-operator-width,9rem)]"
      element :value_cell, "relative min-w-12 basis-[var(--filter-value-width,12rem)] self-stretch"
      element :cell, "w-full min-w-0 justify-between gap-1.5 px-2.5 font-normal has-[>svg]:px-2.5 [&>svg]:text-muted-foreground " \
                     "@max-[7rem]/cell:gap-0 @max-[7rem]/cell:[&>svg]:hidden @max-[5rem]/cell:[&_span>svg]:hidden"
      element :cell_label, "flex min-w-0 items-center gap-1.5 truncate"
      element :cell_text, "min-w-0 flex-1 truncate text-start"
      element :inline_input, "h-full"
      element :actions, "flex shrink-0 items-center gap-0.5 pe-1 text-muted-foreground"
      element :action, "hover:inset-ring hover:inset-ring-border data-popup-open:inset-ring " \
                       "data-popup-open:inset-ring-border aria-expanded:inset-ring aria-expanded:inset-ring-border"
      element :grip, "cursor-grab touch-none focus-visible:text-foreground active:cursor-grabbing"
      element :group, "min-w-0 flex-1 rounded-md bg-muted/40 ps-2 pe-0 inset-ring inset-ring-border " \
                      "data-drop-into:bg-muted/60 data-drop-into:outline-1 data-drop-into:-outline-offset-2 " \
                      "data-drop-into:outline-border data-drop-into:outline-solid"
      element :group_header, "flex h-2 items-center"
      element :group_children, "@container/track flex flex-col gap-3"
      element :group_empty, "rounded-md border border-dashed px-2 py-3 text-center text-xs text-foreground/70 " \
                            "data-drop-into:border-primary/60 data-drop-into:bg-primary/5 data-drop-into:text-primary"
      element :group_footer, "flex flex-nowrap items-center gap-2 pt-2 pb-2 text-muted-foreground"
      element :group_add, "min-w-0 shrink overflow-hidden font-normal"
      element :footer, "relative -mt-3 flex flex-wrap items-center gap-2 px-[calc(var(--filter-panel-pad)+3px)] pt-5 " \
                       "pe-[calc(var(--filter-panel-pad)+7px)] data-empty:mt-0 data-empty:pt-0 " \
                       "data-drop-into:after:absolute data-drop-into:after:start-(--filter-panel-pad) " \
                       "data-drop-into:after:end-[calc(var(--filter-panel-pad)+4px)] data-drop-into:after:top-0 " \
                       "data-drop-into:after:h-0.5 data-drop-into:after:rounded-full data-drop-into:after:bg-primary"
      element :footer_button, "shrink-0 font-normal"
      element :clear_all, "ms-auto shrink-0 text-muted-foreground hover:text-foreground"
      element :empty, "flex flex-col items-center justify-center gap-1 px-(--filter-panel-pad) py-8 text-center"
      element :empty_icon, "mb-1 flex size-9 items-center justify-center rounded-full bg-muted text-muted-foreground " \
                           "[&_svg]:size-4"
      element :empty_title, "text-sm font-medium"
      element :empty_hint, "text-xs text-muted-foreground"

      # The value editors.
      element :editor, "flex w-full flex-col gap-2 p-2"
      element :editor_text, "w-72 max-w-[calc(100vw-2rem)] min-w-0"
      element :editor_number, "w-56 min-w-0"
      element :editor_list, "w-48 min-w-0 gap-0 p-0"
      element :editor_boolean, "w-40 min-w-0 gap-0 p-0"
      element :editor_operators, "w-auto min-w-40 gap-0 p-0"
      element :editor_group, "w-full"
      element :range, "flex items-center gap-1.5"
      element :range_word, "text-xs text-muted-foreground"
      element :editor_footer, "flex items-center justify-end gap-1.5 pt-1"
      element :choice_row, "flex cursor-pointer items-center gap-2 rounded-md px-2 py-1 leading-normal font-normal " \
                           "hover:bg-accent"
      element :choice_hint, "text-xs text-muted-foreground"
      element :choice_footer, "mt-1 flex items-center justify-between gap-2 border-t ps-2 pt-1"
      element :readout, ""
    end
  end
end
