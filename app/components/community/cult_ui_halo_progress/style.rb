# frozen_string_literal: true

module Community
  module CultUiHaloProgress
    # Style dictionary for the halo progress. The frame, the rim's shape and
    # the caption row are classes here; the track's and the fill's looks,
    # the blob's colours and travel, and the spring are in the item's
    # stylesheet, which reads data-slots under the root.
    class Style < Poetry::Core::Style
      base "flex w-full min-w-32 flex-wrap gap-2"

      element :row, "flex w-full items-baseline justify-between gap-3"
      element :label, "font-medium text-foreground text-xs/relaxed"
      element :value, "text-muted-foreground text-xs/relaxed tabular-nums"

      # A 1px pill frame the rim shows through, round Poetry's bar.
      element :frame, "relative min-w-32 w-full rounded-full p-px"
      element :rim, "pointer-events-none absolute inset-0 z-0 overflow-hidden rounded-full"
      element :glow, "absolute inset-x-0 bottom-0 h-1/2"
      element :blob, "-bottom-3 absolute h-10 w-32 blur-xl"

      # Poetry's progress over the rim; its track and fill are restyled by
      # the item's stylesheet.
      element :bar, "relative z-10 w-full gap-0"
    end
  end
end
