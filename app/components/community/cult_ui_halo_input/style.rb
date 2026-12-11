# frozen_string_literal: true

module Community
  module CultUiHaloInput
    # Style dictionary for the halo input. Layout, borders, focus and the
    # invalid look are classes here; the rim's colours and travel, the fill
    # and the shadow values are in the item's stylesheet, which reads the
    # frame's data-translucent.
    class Style < Poetry::Core::Style
      base "relative isolate w-full max-w-full rounded-xl p-px"

      # The rim: clipped to the frame's inner round (12px less the 1px frame).
      element :rim, "pointer-events-none absolute inset-0 z-0 overflow-hidden rounded-[11px]"
      element :glows, "absolute inset-0"
      element :glow_warm, "absolute inset-0 blur-2xl"
      element :glow_cool, "absolute inset-0 opacity-70 blur-xl dark:opacity-50"
      element :glow, "absolute inset-x-0 bottom-0 h-1/2"
      element :blob_primary, "absolute -bottom-4 h-14 w-44 blur-xl"
      element :blob_secondary, "absolute -bottom-3 h-11 w-36 blur-lg"

      # The bordered fill, with the inset top highlight on its ::before.
      element :surface, "relative z-1 rounded-[11px] border border-(--cult-ui-halo-input-border) outline-none " \
                        "shadow-(--cult-ui-halo-input-shadow) dark:border-border/80 " \
                        "before:pointer-events-none before:absolute before:inset-0 before:z-0 before:rounded-[10px] " \
                        "before:shadow-[inset_0_1px_0_rgba(255,255,255,0.55)] before:content-[''] " \
                        "dark:before:shadow-[inset_0_1px_0_rgba(255,255,255,0.05)] " \
                        "transition-[border-color,box-shadow] duration-200 ease-out " \
                        "focus-within:border-ring/80 focus-within:ring-2 focus-within:ring-ring/30"
      element :surface_translucent, "backdrop-blur-xl backdrop-saturate-150"
      element :surface_invalid, "border-destructive/90 focus-within:border-destructive " \
                                "focus-within:ring-destructive/25 dark:border-destructive/70"
      element :content, "relative z-1"

      element :row_line, "flex min-h-11 w-full items-center gap-2 rounded-[10px] px-3 py-2"
      element :row_multiline, "rounded-[10px] px-3 py-2"
      element :leading, "flex shrink-0 items-center text-muted-foreground [&_svg]:size-4"
      element :trailing, "flex shrink-0 items-center text-muted-foreground [&_svg]:size-4"

      # The field drops Poetry's own chrome: the frame draws border and ring.
      FIELD = "h-auto min-h-0 w-full min-w-0 flex-1 rounded-none border-0 bg-transparent px-0 py-0 text-base " \
              "text-foreground shadow-none outline-none placeholder:text-muted-foreground md:text-sm " \
              "transition-[color,opacity] duration-200 ease-out dark:bg-transparent " \
              "focus-visible:border-0 focus-visible:ring-0 aria-invalid:border-0 aria-invalid:ring-0 " \
              "dark:aria-invalid:border-0 dark:aria-invalid:ring-0 disabled:pointer-events-none disabled:opacity-50"
      element :input, FIELD
      element :textarea, "#{FIELD} field-sizing-content min-h-[5.5rem] resize-y"
    end
  end
end
