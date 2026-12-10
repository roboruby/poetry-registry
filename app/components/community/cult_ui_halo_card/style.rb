# frozen_string_literal: true

module Community
  module CultUiHaloCard
    # Style dictionary for the card and its buttons. The layout, the token
    # borders and the type are classes here; the rim's colours, its
    # travel, the fills and the shadow values are in the item's
    # stylesheet, which reads the state from the root (the card's hover and
    # focus inside it) and from each button. A shadow class here names a
    # custom property that stylesheet sets for light and dark.
    class Style < Poetry::Core::Style
      base "relative w-full max-w-full"

      # The 1px frame the rim shows through, around the surface.
      element :frame, "relative rounded-2xl p-px"

      # The rim: three blurred blobs in the frame's bottom 58%, clipped to
      # its corners. Colour, place and travel come from the stylesheet.
      element :rim, "pointer-events-none absolute inset-0 z-0 overflow-hidden rounded-2xl"
      element :glow, "absolute inset-x-0 bottom-0 h-[58%]"
      element :blob_primary, "absolute -bottom-10 h-32 w-88 blur-2xl"
      element :blob_secondary, "absolute -bottom-7 h-24 w-52 blur-2xl"
      element :blob_tertiary, "absolute -bottom-5 h-20 w-44 blur-xl"

      # The surface over the rim: its fill is the stylesheet's.
      element :surface, "relative z-0 flex flex-col gap-6 rounded-[15px] border border-border/90 dark:border-border " \
                        "shadow-(--cult-ui-halo-card-shadow) outline-none " \
                        "transition-[background-color,backdrop-filter,border-color,box-shadow] duration-200 ease-out"
      element :surface_interactive, "hover:border-ring/50 hover:shadow-(--cult-ui-halo-card-shadow-lit) dark:hover:border-ring/60 " \
                                    "focus-within:border-ring/70 focus-within:shadow-(--cult-ui-halo-card-shadow-lit) " \
                                    "dark:focus-within:border-ring/55"
      element :surface_translucent, "backdrop-blur-xl backdrop-saturate-150"

      # padding: (none has no entry)
      element :surface_padding_sm, "p-4"
      element :surface_padding_md, "p-6"
      element :surface_padding_lg, "p-8"

      # The light that runs along the rim while the card is lit: a band as
      # wide as the frame's border, masked to it, holding a soft bloom and
      # a brighter core that ride the stylesheet's offset path.
      element :trail, "pointer-events-none absolute inset-0 z-10 rounded-2xl"
      element :trail_band, "pointer-events-none absolute inset-0 rounded-[inherit] border border-transparent " \
                           "[mask-clip:padding-box,border-box] [mask-composite:intersect] " \
                           "[mask-image:linear-gradient(transparent,transparent),linear-gradient(#000,#000)]"
      element :trail_bloom, "absolute opacity-95 dark:opacity-[0.98]"
      element :trail_core, "absolute dark:opacity-[0.94]"
      element :trail_bloom_fill, "size-full rounded-[999px]"
      element :trail_core_fill, "size-full rounded-[999px]"

      element :header, "grid auto-rows-min items-start gap-x-4 gap-y-1.5"
      element :header_with_action, "grid-cols-[1fr_auto]"
      element :header_with_description, "grid-rows-[auto_auto]"
      element :title, "col-start-1 row-start-1 text-balance font-semibold text-foreground text-lg leading-tight tracking-tight antialiased"
      element :description, "col-start-1 row-start-2 text-pretty text-muted-foreground text-sm leading-relaxed"
      element :action, "col-start-2 row-span-2 row-start-1 self-start justify-self-end"
      element :content, "flex min-h-0 flex-col gap-3"
      element :footer, "flex flex-wrap items-center justify-end gap-2"

      # A card button: the wrapper, and for primary a pill rim of the same
      # three blobs in its bottom half; for secondary a fixed gradient ring.
      element :button, "relative inline-flex max-w-full"
      element :button_frame, "relative rounded-full p-px"
      element :button_rim, "pointer-events-none absolute inset-0 overflow-hidden rounded-full"
      element :button_glow, "absolute inset-x-0 bottom-0 h-1/2"
      element :button_blob_primary, "absolute -bottom-5 h-20 w-56 blur-2xl"
      element :button_blob_secondary, "absolute -bottom-4 h-16 w-40 blur-xl"
      element :button_blob_tertiary, "absolute -bottom-3 h-14 w-32 blur-lg"
      element :button_ring, "rounded-full p-px opacity-95 transition-opacity duration-200 ease-out hover:opacity-100"

      # The face: Poetry's button, its theme's look outranked by these
      # utilities. A disabled face fades and takes no pointer.
      element :button_face, "relative flex min-w-0 select-none items-center justify-center rounded-full " \
                            "border border-border/90 dark:border-border font-medium text-foreground text-sm tracking-tight antialiased " \
                            "shadow-(--cult-ui-halo-card-button-shadow) outline-none duration-200 ease-out " \
                            "focus-visible:border-ring/70 focus-visible:ring-2 focus-visible:ring-ring/30 dark:focus-visible:border-ring/45 " \
                            "enabled:active:scale-[0.96] motion-reduce:enabled:active:scale-100 " \
                            "disabled:pointer-events-none disabled:opacity-50"
      element :button_face_primary, "transition-[transform,background-color,backdrop-filter,border-color,box-shadow] " \
                                    "hover:border-ring/50 hover:shadow-(--cult-ui-halo-card-button-shadow-lit) dark:hover:border-ring/60 " \
                                    "backdrop-blur-xl backdrop-saturate-150"
      element :button_face_secondary, "bg-muted transition-[background-color,border-color,box-shadow,color,transform] " \
                                      "hover:border-ring/50 hover:bg-accent hover:text-accent-foreground"

      # size:
      element :button_face_default, "h-auto min-h-11 gap-2 px-6 py-2.5"
      element :button_face_icon, "size-11 p-0 [&_svg]:shrink-0"
    end
  end
end
