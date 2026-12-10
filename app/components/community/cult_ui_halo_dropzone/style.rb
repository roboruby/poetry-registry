# frozen_string_literal: true

module Community
  module CultUiHaloDropzone
    # Style dictionary for the dropzone, its success state and its upload
    # rows. Layout, token borders and type are classes here; the rim's
    # colours and travel, the fills, the shadow values, the state changes
    # and the entrances are in the item's stylesheet, which reads the
    # state from the zone (hover and focus) and from the root (a drag over
    # it, the success state). A shadow class here names a custom property
    # that stylesheet sets for light and dark.
    class Style < Poetry::Core::Style
      base "relative flex w-full min-w-0 max-w-2xl flex-col gap-6"

      # The visually hidden native input, the form's value.
      element :input, "sr-only"

      # The label the picker opens from: focusable, dimmed and inert when disabled.
      element :zone, "relative block cursor-pointer rounded-2xl outline-none " \
                     "focus-visible:ring-2 focus-visible:ring-ring/40 focus-visible:ring-offset-2 focus-visible:ring-offset-background"
      element :zone_disabled, "pointer-events-none cursor-not-allowed opacity-60"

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
      element :surface, "relative z-0 flex min-h-44 flex-col items-center justify-center gap-3 rounded-[15px] " \
                        "border border-border/90 px-6 py-8 dark:border-border shadow-(--cult-ui-halo-dropzone-shadow) outline-none " \
                        "transition-[background-color,backdrop-filter,border-color,box-shadow] duration-200 ease-out"
      element :surface_interactive, "hover:border-ring/50 hover:shadow-(--cult-ui-halo-dropzone-shadow-lit) dark:hover:border-ring/60"
      element :surface_translucent, "backdrop-blur-xl backdrop-saturate-150"

      # The light that runs along the rim while the zone is lit: a band as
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

      # At rest: the upload mark, the line and the format hint.
      element :idle, "flex min-h-[8.5rem] w-full max-w-full flex-col items-center justify-center gap-3 text-center"
      element :idle_icon, "flex size-12 items-center justify-center rounded-full bg-muted text-muted-foreground " \
                          "shadow-foreground/10 shadow-sm ring-1 ring-foreground/10"
      element :idle_glyph, "size-5 shrink-0"
      element :empty_label, "max-w-md text-balance text-foreground text-sm leading-relaxed"
      element :format_hint, "text-muted-foreground text-xs"

      # After a drop or a pick: a check, the success line and the thumbnails.
      element :success, "flex w-full max-w-full flex-col items-center gap-4 text-center"
      element :success_plain, "min-h-[8.5rem] justify-center"
      element :success_badge, "flex items-center justify-center gap-2 text-success"
      element :success_mark, "flex size-9 shrink-0 items-center justify-center rounded-full bg-success/15 ring-1 ring-success/25"
      element :success_check, "size-[18px] stroke-[2.25px]"
      element :success_label, "text-balance font-medium text-foreground text-sm tracking-tight"
      element :thumbnails, "flex w-full flex-wrap justify-center gap-x-4 gap-y-3"
      element :thumbnail, "flex w-19 min-w-0 flex-col items-center gap-1.5"
      element :thumbnail_tile, "relative size-16 overflow-hidden rounded-[11px] bg-muted/25 ring-1 ring-foreground/12 ring-inset " \
                               "shadow-(--cult-ui-halo-dropzone-tile-shadow) dark:bg-foreground/4"
      element :thumbnail_image, "size-full object-cover"
      element :thumbnail_caption, "line-clamp-2 w-full max-w-19 text-center text-[10px] text-muted-foreground leading-snug"

      # A file's glyph in a tile, centred on a soft wash.
      element :glyph_well, "flex size-full items-center justify-center bg-linear-to-b from-muted/40 to-muted/5 p-1.5"
      element :glyph, "pointer-events-none h-[34px] w-[34px] max-h-[85%] max-w-[85%] shrink-0"
      element :glyph_icon, "text-muted-foreground"

      # The rows a host renders from its own uploads.
      element :uploads, "flex flex-col gap-3"
      element :upload, "rounded-xl border border-border/80 bg-card/90 p-3 shadow-(--cult-ui-halo-dropzone-row-shadow) " \
                       "dark:border-border dark:bg-card/60"
      element :upload_head, "flex items-start gap-3"
      element :upload_tile, "relative flex size-11 shrink-0 items-center justify-center overflow-hidden rounded-[10px] bg-background " \
                            "ring-1 ring-foreground/8 shadow-(--cult-ui-halo-dropzone-row-tile-shadow) dark:bg-muted/40 dark:ring-foreground/10"
      element :upload_image, "size-full object-cover"
      element :upload_text, "min-w-0 flex-1 pt-0.5"
      element :upload_line, "flex items-start justify-between gap-2"
      element :upload_name_box, "min-w-0"
      element :upload_name, "truncate font-medium text-foreground text-sm leading-tight tracking-tight"
      element :upload_size, "mt-0.5 text-muted-foreground text-xs tabular-nums leading-none"
      element :upload_remove, "shrink-0 text-muted-foreground hover:bg-muted hover:text-foreground " \
                              "active:scale-[0.96] motion-reduce:active:scale-100"
      element :upload_remove_icon, "size-4"
      element :upload_progress, "mt-3 flex-nowrap items-center"
    end
  end
end
