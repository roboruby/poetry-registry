# frozen_string_literal: true

module Community
  module ReuiCascader
    # The cascader's classes, as the original's vega style sets them. The
    # trigger is an outline button with the value and a chevron; the panel
    # a popover surface with no padding of its own, a ring for an edge and
    # the list bounded by the space under the trigger (24rem at most). Rows
    # are 8px in from each side, 32px from the end where a check or a box
    # sits; a highlighted row takes the accent fill and repaints every part
    # of it but the marks of a choice. A tree row is indented 16px a level
    # through --reui-cascader-indent, which the item's stylesheet sets from
    # the row's depth.
    class Style < Poetry::Core::Style
      base "group/reui-cascader"

      # Trigger and value.
      element :trigger, "[&_svg:not([class*='size-'])]:size-4"
      element :trigger_icon, "pointer-events-none size-4 shrink-0 text-muted-foreground"
      element :trigger_icon_empty, "group-[:not([data-empty])]/reui-cascader:hidden"
      element :value, "flex min-w-0 items-center gap-1 truncate"
      element :value_placeholder, "truncate text-muted-foreground"
      element :value_icon, "flex shrink-0 items-center text-muted-foreground"
      element :value_segment, "truncate"
      element :value_segment_muted, "truncate text-muted-foreground"
      element :value_separator, "size-3 shrink-0 opacity-50 rtl:-scale-x-100"
      element :value_ellipsis, "shrink-0 text-muted-foreground"
      element :value_list, "flex min-w-0 flex-1 items-center gap-1.5 text-start"
      element :value_names, "min-w-0 truncate"
      element :value_count, "shrink-0 text-muted-foreground"

      # The popup and the panel.
      element :content, "relative flex max-h-(--available-height) max-w-(--available-width) " \
                        "min-w-(--anchor-width) flex-col gap-0 overflow-hidden rounded-md border-0 bg-popover p-0 " \
                        "text-popover-foreground shadow-md ring-1 ring-foreground/10 transition-none w-80"
      element :panel, "flex max-h-full min-h-0 w-full flex-col"
      element :inline_panel, "rounded-md border bg-popover text-popover-foreground"

      # The search row and the trail.
      element :nav, "flex shrink-0 flex-col gap-1 border-b border-border/60 px-1.5 py-1"
      element :input_row, "flex h-8 shrink-0 items-center gap-1"
      element :back, "peer flex size-6 shrink-0 items-center justify-center rounded-md text-muted-foreground " \
                     "outline-hidden transition-colors hover:bg-accent hover:text-accent-foreground " \
                     "focus-visible:ring-2 focus-visible:ring-ring/50"
      element :back_icon, "size-4 rtl:-scale-x-100"
      element :input, "h-full w-full min-w-0 flex-1 bg-transparent px-1.5 text-sm outline-hidden " \
                      "placeholder:text-muted-foreground disabled:cursor-not-allowed disabled:opacity-50 " \
                      "peer-[:not([hidden])]:ps-0"
      element :breadcrumb, "flex min-w-0 shrink-0 items-center gap-0.5 px-3 pt-1.5 pb-0.5 text-xs text-muted-foreground"
      element :crumb, "max-w-32 truncate rounded-sm outline-hidden transition-colors hover:text-foreground " \
                      "focus-visible:ring-2 focus-visible:ring-ring/50"
      element :crumb_current, "max-w-32 truncate font-medium text-foreground"
      element :crumb_separator, "size-3 shrink-0 opacity-50 rtl:-scale-x-100"
      element :crumb_ellipsis, "shrink-0"

      # Empty, loading and error, one shown at a time by data-state.
      element :empty, "w-full justify-center py-2 text-center text-sm text-muted-foreground flex group/reui-cascader-empty"
      element :empty_text, "hidden group-data-[state=empty]/reui-cascader-empty:block"
      element :empty_loading, "hidden w-full items-center justify-center group-data-[state=loading]/reui-cascader-empty:flex"
      element :empty_error, "hidden flex-col items-center gap-1.5 group-data-[state=error]/reui-cascader-empty:flex"
      element :retry, "rounded-md px-2 py-0.5 font-medium text-foreground outline-hidden transition-colors " \
                      "hover:bg-accent focus-visible:ring-2 focus-visible:ring-ring/50"

      # The list: a shell, a bound, a scrollport and the rows' box.
      element :list_shell, "relative flex max-h-full min-h-0"
      element :list_bounds, "flex w-full min-w-0 flex-col overscroll-contain " \
                            "max-h-[min(var(--available-height,100vh),var(--reui-cascader-max-height,24rem))]"
      element :list_scroll, "size-full min-h-0 overflow-y-auto overscroll-contain scroll-py-1"
      element :list, "group/reui-cascader-list p-1 outline-hidden"

      # A row and its parts.
      element :item, "relative flex w-full cursor-default items-center gap-2 rounded-sm py-1.5 text-sm outline-hidden " \
                     "select-none data-highlighted:bg-accent data-highlighted:text-accent-foreground " \
                     "data-highlighted:**:text-accent-foreground data-disabled:pointer-events-none " \
                     "data-disabled:opacity-50 [&_svg]:pointer-events-none [&_svg]:shrink-0 " \
                     "[&_svg:not([class*='size-'])]:size-4"
      element :item_flush, "ps-2 pe-2"
      element :item_gutter, "ps-2 pe-8"
      element :item_tree, "ps-[calc(0.5rem+var(--reui-cascader-indent,0px))]"
      element :item_icon, "flex shrink-0 items-center justify-center text-muted-foreground"
      element :item_body, "flex min-w-0 flex-1 flex-col items-start gap-0.5"
      element :item_label, "w-full truncate text-start"
      element :item_description, "w-full truncate text-start text-xs text-muted-foreground"
      element :item_path, "hidden w-full items-center gap-0.5 truncate text-start text-xs text-muted-foreground " \
                          "group-data-[search=deep]/reui-cascader-list:flex"
      element :item_path_part, "truncate"
      element :item_trailing, "ms-auto flex shrink-0 items-center gap-1 text-xs text-muted-foreground tabular-nums"
      element :item_count, "data-[selected-count]:text-primary!"
      element :item_tree_count, "ms-auto shrink-0 text-xs text-muted-foreground tabular-nums " \
                                "data-[selected-count]:text-primary!"
      element :affordance, "flex size-5 shrink-0 items-center justify-center rounded-sm " \
                           "group/reui-cascader-affordance"
      element :affordance_hover, "transition-[background-color,box-shadow,color] hover:bg-background " \
                                 "hover:text-foreground! hover:shadow-xs hover:**:text-foreground!"
      element :chevron, "-me-0.5 data-[state=error]:text-destructive data-[state=loading]:pointer-events-none"
      element :expander, "-ms-0.5 text-muted-foreground data-[state=error]:text-destructive " \
                         "data-[state=loading]:pointer-events-none in-data-[disabled]:in-data-[expanded]:pointer-events-auto"
      element :expander_spacer, "-ms-0.5 flex size-5 shrink-0"
      element :chevron_icon, "size-4 rtl:-scale-x-100 group-data-[state=loading]/reui-cascader-affordance:hidden " \
                             "group-data-[state=error]/reui-cascader-affordance:hidden"
      element :expander_icon, "size-4 transition-transform rtl:-scale-x-100 in-data-[expanded]:rotate-90 " \
                              "in-data-[expanded]:rtl:scale-x-100 " \
                              "group-data-[state=loading]/reui-cascader-affordance:hidden " \
                              "group-data-[state=error]/reui-cascader-affordance:hidden"
      element :spinner_icon, "hidden size-4 animate-spin motion-reduce:animate-none " \
                             "group-data-[state=loading]/reui-cascader-affordance:block"
      element :retry_icon, "hidden size-4 group-data-[state=error]/reui-cascader-affordance:block"
      element :indicator, "pointer-events-none absolute end-2 hidden size-4 items-center justify-center " \
                          "in-data-[selected]:flex"
      element :indicator_multiple, "pointer-events-none absolute end-2 flex size-4 items-center justify-center"
      element :check, "pointer-events-none text-foreground! **:text-foreground!"
      element :checkbox, "flex size-4 shrink-0 items-center justify-center rounded-[4px] border border-input " \
                         "transition-colors in-data-[selected]:border-primary in-data-[selected]:bg-primary " \
                         "in-data-[selected]:text-primary-foreground in-data-[indeterminate]:border-primary " \
                         "in-data-[indeterminate]:bg-primary in-data-[indeterminate]:text-primary-foreground"
      element :checkbox_spacer, "size-4 shrink-0"
      element :tick, "size-3 text-primary-foreground! opacity-0 **:text-primary-foreground! " \
                     "in-data-[selected]:opacity-100 in-data-[indeterminate]:hidden"
      element :dash, "hidden size-3 text-primary-foreground! **:text-primary-foreground! in-data-[indeterminate]:block"
      element :more, "relative flex w-full cursor-default items-center justify-center gap-1.5 rounded-sm py-1.5 ps-2 " \
                     "pe-2 text-xs text-muted-foreground outline-hidden select-none hover:text-foreground " \
                     "data-highlighted:bg-accent data-highlighted:text-accent-foreground " \
                     "data-[state=loading]:hover:text-muted-foreground"
      element :more_spinner, "hidden size-3.5 animate-spin motion-reduce:animate-none in-data-[state=loading]:block"
      element :more_text, "in-data-[state=loading]:hidden in-data-[state=error]:hidden"
      element :more_loading, "hidden in-data-[state=loading]:inline"
      element :more_error, "hidden in-data-[state=error]:inline"
      element :more_retry, "hidden font-medium text-foreground in-data-[state=error]:inline"

      # Groups, headings and rules for composed rows.
      element :group, "flex flex-col"
      element :label, "block truncate py-1.5 ps-2 pe-2 text-xs text-muted-foreground"
      element :separator, "-mx-1 my-1 h-px shrink-0 bg-border"

      element :status, "sr-only"
      element :hint, "sr-only"
    end
  end
end
