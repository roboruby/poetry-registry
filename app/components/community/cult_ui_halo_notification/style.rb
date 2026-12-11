# frozen_string_literal: true

module Community
  module CultUiHaloNotification
    # Style dictionary for the notification. The layout, the token borders
    # and the type are classes here; the slide, the rim's colours and
    # travel, the fills, the shadow values and the letters' fade are in the
    # item's stylesheet, which reads the state from the root (closed, the
    # side it slides from) and from each card (its rim variant, hover and
    # focus inside it). A shadow class here names a custom property that
    # stylesheet sets for light and dark.
    class Style < Poetry::Core::Style
      base "w-full"

      # One message: a live region round its card, the shown one alone.
      element :message, "w-full"

      # The card: a 1px frame the rim shows through, round the surface.
      element :card, "relative w-full max-w-full text-left"
      element :frame, "relative rounded-2xl p-px"

      # The rim: three blurred blobs in the frame's bottom 58%, clipped to
      # its corners. Colour, place and travel come from the stylesheet.
      element :rim, "pointer-events-none absolute inset-0 z-0 overflow-hidden rounded-[calc(1rem-1px)]"
      element :glow, "absolute inset-x-0 bottom-0 h-[58%]"
      element :blob_primary, "absolute -bottom-10 h-32 w-88 blur-2xl"
      element :blob_secondary, "absolute -bottom-7 h-24 w-52 blur-2xl"
      element :blob_tertiary, "absolute -bottom-5 h-20 w-44 blur-xl"

      # The surface over the rim: its fill is the stylesheet's.
      element :surface, "relative z-0 flex flex-col gap-6 rounded-[calc(1rem-1px)] border border-border/90 p-4 " \
                        "shadow-(--cult-ui-halo-notification-shadow) outline-none dark:border-border " \
                        "transition-[background-color,backdrop-filter,border-color,box-shadow] duration-200 ease-out"
      element :surface_interactive, "hover:border-ring/50 hover:shadow-(--cult-ui-halo-notification-shadow-lit) " \
                                    "dark:hover:border-ring/60 focus-within:border-ring/70 " \
                                    "focus-within:shadow-(--cult-ui-halo-notification-shadow-lit) dark:focus-within:border-ring/55"
      element :surface_translucent, "backdrop-blur-xl backdrop-saturate-150"

      # The light that runs along the rim while a dismissible card is lit:
      # a band as wide as the frame's border, masked to it, holding a soft
      # bloom and a brighter core that ride the stylesheet's offset path.
      element :trail, "pointer-events-none absolute inset-0 z-10 rounded-[calc(1rem-1px)]"
      element :trail_band, "pointer-events-none absolute inset-0 rounded-[inherit] border border-transparent " \
                           "[mask-clip:padding-box,border-box] [mask-composite:intersect] " \
                           "[mask-image:linear-gradient(transparent,transparent),linear-gradient(#000,#000)]"
      element :trail_bloom, "absolute opacity-95 dark:opacity-[0.98]"
      element :trail_core, "absolute dark:opacity-[0.94]"
      element :trail_bloom_fill, "size-full rounded-[999px]"
      element :trail_core_fill, "size-full rounded-[999px]"

      # The words beside the dismiss button.
      element :row, "flex gap-3"
      element :text, "min-w-0 flex-1 space-y-1.5"
      element :title, "block text-balance font-semibold text-foreground text-sm leading-snug antialiased"
      element :description, "block text-pretty text-muted-foreground text-sm leading-relaxed"
      element :words, "sr-only"
      element :glyph, "inline"

      # The dismiss button's face: Poetry's ghost icon button, its theme's
      # look outranked by these utilities.
      element :dismiss, "relative -mt-1 -mr-1 inline-flex size-8 shrink-0 items-center justify-center rounded-full " \
                        "text-muted-foreground transition-colors hover:bg-muted/80 hover:text-foreground " \
                        "focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring " \
                        "focus-visible:ring-offset-2 focus-visible:ring-offset-background"
      element :dismiss_icon, "size-4"
    end
  end
end
