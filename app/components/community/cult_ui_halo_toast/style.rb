# frozen_string_literal: true

module Community
  module CultUiHaloToast
    # Style dictionary for the halo toast. The layout, the token borders and
    # the type are classes here; the rim's colours and travel, the fills,
    # the shadow values and the glyphs' fade are in the item's stylesheet,
    # which reads the state from the card (its rim variant, its surface's
    # kind, hover and focus inside it). A shadow class here names a custom
    # property that stylesheet sets for light and dark.
    class Style < Poetry::Core::Style
      base "relative w-full max-w-full text-left"

      # Poetry's toast round the card: its border, fill, padding and shadow
      # give way to the card's.
      element :toast, "border-0 bg-transparent p-0 text-foreground shadow-none"

      # The card: a 1px frame the rim shows through, round the surface.
      element :frame, "relative rounded-2xl p-px"

      # The rim: three blurred blobs in the frame's bottom 58%, clipped to
      # its corners. Colour, place and travel come from the stylesheet.
      element :rim, "pointer-events-none absolute inset-0 z-0 overflow-hidden rounded-2xl"
      element :glow, "absolute inset-x-0 bottom-0 h-[58%]"
      element :blob_primary, "absolute -bottom-10 h-32 w-88 blur-2xl"
      element :blob_secondary, "absolute -bottom-7 h-24 w-52 blur-2xl"
      element :blob_tertiary, "absolute -bottom-5 h-20 w-44 blur-xl"

      # The surface over the rim: its fill is the stylesheet's.
      element :surface, "relative z-0 flex flex-col gap-6 rounded-[15px] border border-border/90 p-4 " \
                        "shadow-(--cult-ui-halo-toast-shadow) outline-none dark:border-border " \
                        "transition-[background-color,backdrop-filter,border-color,box-shadow] duration-200 ease-out " \
                        "hover:border-ring/50 hover:shadow-(--cult-ui-halo-toast-shadow-lit) dark:hover:border-ring/60 " \
                        "focus-within:border-ring/70 focus-within:shadow-(--cult-ui-halo-toast-shadow-lit) " \
                        "dark:focus-within:border-ring/55"
      element :surface_translucent, "backdrop-blur-xl backdrop-saturate-150"

      # The light that runs along the rim while the card is lit: a band as
      # wide as the frame's border, masked to it, holding a soft bloom and a
      # brighter core that ride the stylesheet's offset path.
      element :trail, "pointer-events-none absolute inset-0 z-10 rounded-2xl"
      element :trail_band, "pointer-events-none absolute inset-0 rounded-[inherit] border border-transparent " \
                           "[mask-clip:padding-box,border-box] [mask-composite:intersect] " \
                           "[mask-image:linear-gradient(transparent,transparent),linear-gradient(#000,#000)]"
      element :trail_bloom, "absolute opacity-95 dark:opacity-[0.98]"
      element :trail_core, "absolute dark:opacity-[0.94]"
      element :trail_bloom_fill, "size-full rounded-[999px]"
      element :trail_core_fill, "size-full rounded-[999px]"

      # The words beside the close button.
      element :row, "flex items-start gap-2"
      element :text, "min-w-0 flex-1 space-y-1.5"
      element :title, "block text-balance font-semibold text-foreground text-sm leading-snug antialiased"
      element :description, "block text-pretty text-muted-foreground text-sm leading-relaxed"
      element :glyph, "inline"

      # The close button's face: Poetry's ghost icon button, round, bordered
      # and lightly filled, its theme's look outranked by these utilities.
      element :close, "-mt-1 size-8 shrink-0 rounded-full border border-border bg-card/30 p-0 " \
                      "hover:bg-accent hover:text-accent-foreground dark:hover:bg-accent/50"
      element :close_icon, "size-4"
    end
  end
end
