# frozen_string_literal: true

module Community
  module ManifestTable
    # Style dictionary for the table: the inline card (a 458px cap, a title
    # bar, cards below sm and a table from sm, a muted footer) and the
    # fullscreen panel (a toolbar with Filter and Sort popovers, pages).
    # Selection, sort direction and badges ride data attributes the
    # controller writes.
    class Style < Poetry::Core::Style
      base "group/table w-full min-w-0 data-[mode=inline]:max-h-[458px] data-[mode=inline]:rounded-lg data-[mode=inline]:border " \
           "data-[mode=inline]:bg-card data-[mode=fullscreen]:flex data-[mode=fullscreen]:h-full data-[mode=fullscreen]:flex-col " \
           "data-[mode=fullscreen]:bg-background"

      element :bar, "flex h-14 items-center justify-between rounded-t-lg border-b bg-card px-4 py-3"
      element :bar_fullscreen, "flex h-14 items-center justify-between gap-2 px-4 py-3"
      element :title_group, "flex min-w-0 items-center gap-2"
      element :title_image, "size-5 rounded object-cover"
      element :title, "truncate font-medium"
      element :tools, "flex items-center gap-2"
      element :icon, "size-4"
      element :button_icon, "mr-1.5 size-3.5"
      element :icon_button, "text-muted-foreground hover:text-foreground disabled:text-muted-foreground/40 disabled:opacity-100"
      element :expand, "rounded-full bg-background text-muted-foreground hover:text-foreground"

      element :cards_scroll, "overflow-y-auto sm:hidden"
      element :cards, "space-y-2 p-2"
      element :card, "flex w-full flex-col gap-1.5 rounded-md border bg-card p-3 text-left transition-all " \
                     "data-[selected=true]:border-foreground data-[selected=true]:ring-1 data-[selected=true]:ring-foreground"
      element :card_selectable, "cursor-pointer hover:border-foreground/30"
      element :card_line, "flex items-center justify-between"
      element :card_label, "text-xs text-muted-foreground"
      element :card_value, "text-xs font-medium"
      element :card_value_first, "font-semibold"
      element :card_empty, "rounded-md border bg-card p-6 text-center text-sm text-muted-foreground"
      element :skeleton_line, "h-4 w-3/4"

      element :table_scroll, "hidden overflow-y-auto sm:block"
      element :table, "w-full text-sm"
      element :thead, "border-b"
      element :thead_inline, "bg-muted/50"
      element :sticky, "sticky top-0 z-10"
      element :box_head, "w-10 px-3 py-3 group-data-[compact=true]/table:py-2"
      element :all, "flex"
      element :head, "group px-3 py-3 text-left font-medium text-muted-foreground group-data-[compact=true]/table:py-2"
      element :sortable, "cursor-pointer select-none outline-none hover:text-foreground focus-visible:text-foreground"
      element :head_label, "inline-flex items-center gap-1"
      element :head_label_right, "justify-end"
      element :sort_idle, "size-3 opacity-0 group-hover:opacity-30 group-data-[sort=asc]:hidden group-data-[sort=desc]:hidden"
      element :sort_up, "hidden size-3 group-data-[sort=asc]:block"
      element :sort_down, "hidden size-3 group-data-[sort=desc]:block"
      element :row, "group border-b border-border transition-colors last:border-0"
      element :row_selectable, "cursor-pointer outline-none hover:bg-muted/30 focus-visible:bg-muted/30"
      element :cell, "px-3 py-3 group-data-[compact=true]/table:py-2"
      element :first_cell, "font-medium"
      element :center, "text-center"
      element :right, "text-right"
      element :box, "flex size-4 items-center justify-center rounded border border-border transition-colors " \
                    "group-data-[selected=true]:border-foreground group-data-[selected=true]:bg-foreground group-data-[selected=true]:text-background"
      element :box_check, "hidden size-3 group-data-[selected=true]:block"
      element :skeleton, "h-4"
      element :empty, "px-3 py-8 text-center text-muted-foreground"

      element :footer, "flex items-center justify-between rounded-b-lg border-t bg-muted/50 px-4 py-2"
      element :footer_fullscreen, "mt-2 flex items-center justify-between py-3"
      element :meta, "flex items-center gap-1 text-xs text-muted-foreground"
      element :dot, "text-muted-foreground/50"
      element :refresh, "size-4 text-muted-foreground hover:bg-transparent hover:text-foreground disabled:text-muted-foreground/40 disabled:opacity-100"

      element :body_fullscreen, "flex-1 overflow-auto px-4"
      element :x_scroll, "overflow-x-auto"
      element :pagination, "mt-4 flex items-center justify-between"
      element :pager, "flex items-center gap-2"
      element :page_label, "text-sm"

      element :panel_trigger, "h-auto px-2 py-1 font-normal text-muted-foreground hover:text-foreground data-[active=true]:text-foreground"
      element :badge, "ml-1 rounded bg-muted-foreground/20 px-1.5 py-0.5 text-xs"
      element :filter_panel, "w-auto min-w-[400px] max-w-[calc(100vw-2rem)] p-0"
      element :panel_body, "space-y-3 p-3"
      element :muted_text, "text-sm text-muted-foreground"
      element :conditions, "space-y-2"
      element :condition, "flex items-center gap-2"
      element :joiner, "w-12 shrink-0 text-sm text-muted-foreground"
      element :field_trigger, "w-32"
      element :operator_trigger, "w-28"
      element :value_input, "w-32"
      element :remove, "text-muted-foreground hover:text-foreground"
      element :add_row, "pt-1"
      element :add, "border-primary text-primary hover:bg-primary/10"
      element :sort_panel, "w-56 p-0"
      element :sort_body, "space-y-2 p-3"
      element :sort_heading, "text-sm font-medium"
      element :search, "relative"
      element :search_icon, "pointer-events-none absolute top-1/2 left-2 size-4 -translate-y-1/2 text-muted-foreground"
      element :search_input, "pl-8"
      element :sort_list, "max-h-48 space-y-1 overflow-y-auto"
      element :sort_option, "group/option w-full justify-start gap-2 px-2 font-normal data-[sorted=asc]:bg-muted data-[sorted=desc]:bg-muted"
      element :sort_type, "size-4 text-muted-foreground"
      element :sort_name, "flex-1 text-left"
      element :sort_asc, "hidden size-4 text-muted-foreground group-data-[sorted=asc]/option:block"
      element :sort_desc, "hidden size-4 text-muted-foreground group-data-[sorted=desc]/option:block"
    end
  end
end
