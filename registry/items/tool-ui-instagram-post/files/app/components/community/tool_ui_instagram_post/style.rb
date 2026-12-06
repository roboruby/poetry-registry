# frozen_string_literal: true

module Community
  module ToolUiInstagramPost
    # Style dictionary for the Instagram post card.
    class Style < Poetry::Core::Style
      base "flex w-full min-w-0 max-w-xl flex-col gap-3"

      element :card, "overflow-hidden rounded-lg border bg-card text-card-foreground shadow-sm"
      element :header, "flex items-center gap-3 p-3"
      element :avatar, "size-8 rounded-full object-cover"
      element :who, "flex min-w-0 flex-1 items-center gap-1.5"
      element :handle, "truncate text-sm font-semibold"
      element :verified, "size-3.5 shrink-0 text-info"
      element :dot, "text-muted-foreground"
      element :age, "text-sm text-muted-foreground"
      element :logo, "size-5 shrink-0"
      element :grid, "grid aspect-square w-full grid-cols-2 gap-0.5 overflow-hidden"
      element :single, "aspect-square w-full overflow-hidden"
      # The grid's rows size to their photos (no minimum of zero), as the
      # original's do; the square frame crops what overflows it.
      element :column, "h-full"
      element :column_grid, "grid h-full grid-rows-2 gap-0.5"
      element :tile, "relative h-full w-full"
      element :cell, "relative block size-full overflow-hidden bg-muted"
      element :cell_media, "size-full object-cover"
      element :more, "pointer-events-none absolute inset-0 flex items-center justify-center bg-black/50"
      element :more_text, "text-2xl font-semibold text-white"
      element :body, "flex flex-col gap-2 p-3"
      element :actions, "flex items-center gap-1"
      element :action, "h-auto hover:opacity-60"
      element :liked, "fill-destructive text-destructive"
      # The caption's line (a plain div) keeps the body's size and line
      # height, as the original's does: only its handle and text are small.
      element :caption_handle, "text-sm font-semibold"
      element :text, "text-sm leading-relaxed text-pretty break-words whitespace-pre-wrap"
    end
  end
end
