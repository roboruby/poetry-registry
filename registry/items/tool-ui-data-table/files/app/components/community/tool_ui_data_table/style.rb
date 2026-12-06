# frozen_string_literal: true

module Community
  module ToolUiDataTable
    # Style dictionary for the data table: a bordered table in a container
    # wide enough for it, a stack of cards below that width, and the cell
    # formats (deltas, chips, links) on theme tokens.
    class Style < Poetry::Core::Style
      base "@container w-full min-w-0"

      element :table_layout, "hidden @md:block"
      element :table_only, "block"
      element :cards_layout, "@md:hidden"
      element :hidden, "hidden"
      element :scroller, "relative w-full overflow-clip overflow-y-auto rounded-lg border bg-card touch-pan-x"
      element :head_first, "pl-1"
      element :head_last, "pr-1"
      element :sort_button, "w-fit min-w-10 gap-1 font-normal"
      element :sort_button_first, "pl-4"
      element :sort_button_last, "pr-4"
      element :head_label, "truncate"
      element :abbr, "cursor-help border-b border-dotted border-current no-underline"
      element :sort_icon, "min-w-4 shrink-0 text-center"
      element :sort_icon_idle, "opacity-20"
      element :cell, "px-5 py-3"
      element :empty_row, "h-24 bg-card text-center"
      element :left, "text-left"
      element :right, "text-right"
      element :center, "text-center"

      element :cards_empty, "py-8 text-center text-muted-foreground"
      element :cards, "flex flex-col overflow-hidden rounded-2xl border bg-card shadow-xs"
      # One line between cards (the item's own bottom border off), and the
      # head padded and tinted as the original's trigger is: muted while
      # open, a light wash on hover while closed, never underlined. The
      # head's text is medium, as inside the original's trigger; the
      # summary pairs are regular.
      element :card_item, "group/card border-t border-b-0 first:border-t-0"
      element :card_head, "relative rounded-none border-0 px-4 py-3 hover:no-underline active:bg-accent/50 " \
                          "group-data-open/card:bg-muted group-data-closed/card:hover:bg-accent/50"
      element :card_summary, "flex min-w-0 flex-1 flex-col gap-2 text-left [&_a]:relative [&_a]:z-10 " \
                             "[&_[tabindex]]:relative [&_[tabindex]]:z-10"
      element :card_body, "flex flex-col gap-4 px-4 pb-4"
      element :card_toggle, "shrink-0 outline-none after:absolute after:inset-0 after:rounded-md " \
                            "focus-visible:after:ring-[3px] focus-visible:after:ring-ring/50 [&[aria-expanded=true]>svg]:rotate-180"
      element :card_panel, "h-(--collapsible-panel-height) overflow-hidden text-sm transition-[height] duration-200 ease-out " \
                           "data-starting-style:h-0 data-ending-style:h-0 motion-reduce:transition-none"
      element :card_primary, "truncate"
      element :card_secondary, "flex w-full flex-wrap gap-x-4 gap-y-0.5 text-muted-foreground"
      element :card_pair, "flex min-w-0 gap-1 font-normal"
      element :card_details, "flex flex-col gap-2 pt-4 motion-safe:animate-in motion-safe:fade-in-0 motion-safe:slide-in-from-top-1 duration-150"
      element :card_detail, "flex items-start justify-between gap-4"
      element :card_term, "shrink-0 text-muted-foreground"
      element :card_value, "min-w-0 text-pretty wrap-break-word text-foreground"
      element :simple_card, "flex flex-col gap-2 border-t p-4 first:border-t-0"
      element :simple_label, "text-muted-foreground"
      element :simple_value, "min-w-0 wrap-break-word"

      element :blank, "text-muted-foreground"
      element :numeric, "tabular-nums"
      element :delta_good, "tabular-nums text-success"
      element :delta_bad, "tabular-nums text-destructive"
      element :delta_flat, "tabular-nums text-muted-foreground"
      element :delta_arrow, "ml-0.5"
      element :link, "inline-block max-w-full break-words text-accent-foreground underline underline-offset-2 hover:opacity-90"
      element :link_external, "ml-1 inline-block"
      element :chips, "inline-flex flex-wrap items-center gap-1"
      element :chip, "inline-flex items-center rounded-md bg-muted px-2 py-0.5 text-muted-foreground"
      element :more_wrap, "inline-block"
      element :more, "cursor-default rounded-sm text-muted-foreground outline-none focus-visible:ring-2 focus-visible:ring-ring"
    end
  end
end
