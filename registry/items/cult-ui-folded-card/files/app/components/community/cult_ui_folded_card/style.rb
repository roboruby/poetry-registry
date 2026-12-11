# frozen_string_literal: true

module Community
  module CultUiFoldedCard
    # The card's classes: a centred box at most 24rem wide, the fold, the
    # surface and the preview's dashed grid, and the footer's type. The
    # folded shape that clips the card and its surface, and the ring that
    # follows it, are in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "relative mx-auto w-full max-w-sm"

      element :fold, "pointer-events-none absolute top-0 right-0 z-30 size-10 border-b border-l border-border bg-muted"
      element :link, "group relative block overflow-hidden bg-card text-foreground no-underline outline-none"
      element :border, "pointer-events-none absolute inset-0 z-20 rounded-tl-xl rounded-b-xl"
      element :preview, "relative h-[228px] overflow-hidden rounded-tl-xl rounded-b-xl bg-muted/40"
      element :grid, "pointer-events-none absolute inset-0"
      element :grid_rows, "absolute inset-0 flex flex-col"
      element :grid_columns, "absolute inset-0 flex"
      element :line_row, "flex-1 border-dashed border-border/30 [&:not(:first-child)]:border-t"
      element :line_column, "flex-1 border-dashed border-border/30 [&:not(:first-child)]:border-l"
      element :footer, "flex flex-col gap-2 border-t border-border bg-card px-4 py-3"
      element :heading, "flex items-center gap-2"
      element :title, "text-sm font-medium text-foreground"
      element :badge, "rounded-full bg-primary px-2 py-0.5 text-xs font-medium text-primary-foreground"
      element :description, "line-clamp-3 text-sm leading-relaxed text-muted-foreground"
      element :tail, ""
    end
  end
end
