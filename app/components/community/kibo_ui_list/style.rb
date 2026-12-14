# frozen_string_literal: true

module Community
  module KiboUiList
    # The original's list: full-width groups stacked down the page, each a
    # muted panel that darkens while a dragged item is over it, headed by a
    # tinted band and holding rows with a border and a small shadow.
    class Style < Poetry::Core::Style
      base "flex size-full min-w-0 flex-col"

      element :group, "bg-secondary transition-colors data-[over]:bg-foreground/10"
      element :header, "flex shrink-0 items-center gap-2 bg-foreground/5 p-3"
      element :dot, "h-2 w-2 shrink-0 rounded-full bg-[var(--kibo-ui-list-color,var(--muted-foreground))]"
      element :title, "m-0 text-sm font-semibold"
      element :items, "flex flex-1 flex-col gap-2 p-3"
      element :item, "relative flex cursor-grab touch-pan-y items-center gap-2 rounded-md border bg-background p-2 " \
                     "shadow-sm outline-none select-none focus-visible:ring-[3px] focus-visible:ring-ring/50 " \
                     "data-[dragging]:z-10 data-[dragging]:cursor-grabbing data-[lifted]:z-10 " \
                     "data-[lifted]:cursor-grabbing data-[lifted]:ring-2 data-[lifted]:ring-primary"
      element :name, "m-0 text-sm font-medium"
      element :instructions, "hidden"
    end
  end
end
