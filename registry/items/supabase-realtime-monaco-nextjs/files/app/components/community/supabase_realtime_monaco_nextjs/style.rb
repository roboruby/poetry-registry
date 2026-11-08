# frozen_string_literal: true

module Community
  module SupabaseRealtimeMonacoNextjs
    # Style dictionary: a bordered editor frame on the theme's background, a
    # muted line-number gutter, and a monospaced, unwrapped editing surface.
    # The remote carets and selections share the surface's font, padding and
    # line height, so a caret's place is its column in ch and its line in lh.
    # Each wears its user's colour, a custom property the item's stylesheet
    # reads.
    class Style < Poetry::Core::Style
      base "block w-full min-w-0"

      element :frame, "flex size-full min-h-0 flex-col overflow-hidden rounded-md border bg-background text-foreground"
      element :body, "flex min-h-0 flex-1"
      element :gutter, "w-12 shrink-0 select-none overflow-hidden py-3 pr-3 text-right font-mono text-sm leading-6 text-muted-foreground"
      element :numbers, "whitespace-pre will-change-transform"
      element :surface, "relative min-w-0 flex-1"
      element :overlay, "pointer-events-none absolute inset-0 overflow-hidden px-2 py-3 font-mono text-sm leading-6"
      element :layer, "relative will-change-transform"
      element :input, "absolute inset-0 size-full resize-none overflow-auto whitespace-pre bg-transparent px-2 py-3 font-mono text-sm " \
                      "leading-6 text-foreground caret-foreground outline-none [tab-size:4]"
      element :caret, "absolute h-[1lh] w-0.5 -ml-px"
      element :selection, "absolute h-[1lh] opacity-20"
    end
  end
end
