# frozen_string_literal: true

module Community
  module ToolUiImage
    # Style dictionary for the image card: a bordered card, a muted frame at
    # the chosen proportions, and a quiet title and source row.
    class Style < Poetry::Core::Style
      base "relative w-full max-w-md min-w-0 sm:min-w-80"

      element :card, "group relative isolate flex w-full min-w-0 flex-col overflow-hidden rounded-xl border bg-card text-sm shadow-xs"
      element :frame, "relative block w-full overflow-hidden bg-muted"
      element :link, "cursor-pointer focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-ring"
      element :image, "absolute inset-0 size-full"
      element :meta, "flex items-center gap-3 px-4 py-3"
      element :source_link, "flex w-full items-center gap-3 text-left hover:opacity-80 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
      element :source_row, "flex w-full items-center gap-3"
      element :icon, "size-8 shrink-0 rounded-full object-cover"
      element :initial, "flex size-8 shrink-0 items-center justify-center rounded-full bg-muted text-xs font-semibold text-muted-foreground uppercase"
      element :title, "line-clamp-1 text-sm font-medium text-foreground"
      element :source, "line-clamp-1 text-xs text-muted-foreground"
    end
  end
end
