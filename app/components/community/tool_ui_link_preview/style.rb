# frozen_string_literal: true

module Community
  module ToolUiLinkPreview
    # Style dictionary for the link preview: a bordered card with the image
    # nudging up on hover, and a quiet site row above the title.
    class Style < Poetry::Core::Style
      base "relative w-full min-w-0 max-w-md"

      element :card, "group relative isolate flex w-full min-w-0 flex-col overflow-hidden rounded-xl border bg-card text-sm shadow-xs"
      element :link, "cursor-pointer outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50"
      element :frame, "relative w-full overflow-hidden bg-muted"
      element :image, "absolute inset-0 size-full object-center transition-transform duration-200 group-hover:scale-[1.01] motion-reduce:transition-none"
      element :body, "flex flex-col gap-2 px-5 py-4"
      element :site, "flex items-center gap-2 text-xs text-muted-foreground"
      element :favicon, "size-4 rounded-full object-cover"
      element :globe, "flex size-4 shrink-0 items-center justify-center rounded-full border border-border/60 bg-muted"
      element :title, "text-base font-medium text-pretty text-foreground"
      element :description, "leading-snug text-pretty text-muted-foreground"
    end
  end
end
