# frozen_string_literal: true

module Community
  module CultUiKanbanBoard
    # The board's layout and type: the original's column header, card and
    # tag geometry, on the theme's muted card, foreground and muted ink.
    # The root is a horizontal scroll region whose padding (taken back by
    # negative margins) keeps a focus ring and a lifted card's shadow in
    # view. Shadows, the hover lift, the press, the done look, the drop
    # target's tint and every colour the original owns are the item's
    # stylesheet.
    class Style < Poetry::Core::Style
      base "-mx-1 -mt-1 -mb-4 block overflow-x-auto px-1 pt-1 pb-4 focus-visible:outline-2 " \
           "focus-visible:outline-offset-2 focus-visible:outline-ring"

      element :grid, "grid grid-flow-col auto-cols-[minmax(150px,1fr)] gap-5"
      element :column, "flex h-full min-h-0 min-w-0 flex-col"
      element :header, "mb-[14px] flex items-center gap-[7px] px-[2px]"
      element :glyph, "size-[13px] shrink-0"
      element :title, "text-[13px] font-bold tracking-[-0.01em] text-foreground"
      element :count, "ml-auto text-[12.5px] font-semibold tabular-nums text-muted-foreground"
      element :zone, "relative flex min-h-0 flex-1 flex-col gap-2 rounded-2xl p-0.5"
      element :indicator, "pointer-events-none mx-auto my-0.5 h-[3px] w-[60%] shrink-0 rounded-full"
      element :list, "m-0 flex list-none flex-col gap-2 p-0"
      element :card, "flex cursor-grab flex-col gap-1.5 rounded-[14px] bg-muted px-2.5 py-2 select-none " \
                     "active:cursor-grabbing focus-visible:outline-2 focus-visible:outline-offset-2 " \
                     "focus-visible:outline-ring"
      element :tags, "flex flex-wrap gap-1"
      element :tag, "inline-block rounded-[6px] px-[7px] py-[2.5px] text-[10.5px] leading-snug font-semibold " \
                    "tracking-wide"
      element :card_title, "text-[11.5px] leading-snug font-semibold text-pretty text-foreground"
      element :footer, "flex items-center justify-between"
      element :avatar, "size-[22px]"
      element :date, "text-[10.5px] font-medium tabular-nums text-muted-foreground"
      element :hint, "hidden"
      element :live, "sr-only"
    end
  end
end
