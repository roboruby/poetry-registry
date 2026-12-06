# frozen_string_literal: true

module Community
  module ToolUiVideo
    # Style dictionary for the video card: a bordered card, a black frame
    # at the chosen proportions, a gradient and the overlay faded in on
    # hover and focus, and quiet metadata below.
    class Style < Poetry::Core::Style
      base "relative w-full max-w-md"

      element :card, "group relative isolate flex w-full min-w-0 flex-col overflow-hidden rounded-xl border bg-card text-sm shadow-xs"
      element :frame, "relative w-full overflow-hidden bg-black"
      element :video, "absolute inset-0 z-10 size-full"
      element :gradient, "pointer-events-none absolute inset-x-0 top-0 z-20 h-32 bg-gradient-to-b from-black/70 to-transparent opacity-0 " \
                         "transition-opacity duration-200 group-hover:opacity-100 group-focus-within:opacity-100"
      element :overlay, "absolute inset-x-0 top-0 z-30 flex items-start justify-between gap-2 px-5 pt-4 opacity-0 transition-opacity " \
                        "duration-200 group-hover:opacity-100 group-focus-within:opacity-100"
      element :title, "line-clamp-2 max-w-[70%] font-semibold text-white drop-shadow-sm"
      element :actions, "flex items-center gap-2"
      # Open is the original's dark see-through pill over the picture.
      element :open, "bg-black/55 text-white hover:bg-black/70"
      element :meta, "flex flex-col gap-1.5 px-4 py-3"
      element :description, "line-clamp-2 text-sm leading-snug text-foreground"
      element :details, "flex flex-wrap items-center gap-x-3 gap-y-1 text-xs text-muted-foreground"
    end
  end
end
