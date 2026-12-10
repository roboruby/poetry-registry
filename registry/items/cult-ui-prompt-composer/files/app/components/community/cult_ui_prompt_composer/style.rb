# frozen_string_literal: true

module Community
  module CultUiPromptComposer
    # Style dictionary for the composer. Layout, token borders and type are
    # classes here; the rim's and the orbs' colours and travel, the fill,
    # the letters' fade, the crossfade between Send and the spinner and the
    # shadow values are in the item's stylesheet, which reads the root's
    # data-loading, data-empty, data-translucent and data-typing and focus
    # in the field. The state classes below key on the same attributes
    # through the root's named group.
    class Style < Poetry::Core::Style
      base "group/cult-ui-prompt-composer relative w-full max-w-2xl"

      # The 1px frame the rim shows through, around the surface.
      element :frame, "relative rounded-2xl p-px"

      # Two large soft orbs and a veil, clipped to the frame, behind the rim.
      element :backdrop, "pointer-events-none absolute inset-0 overflow-hidden rounded-2xl"
      element :orb_a, "absolute -top-32 -left-20 size-88 blur-3xl"
      element :orb_b, "absolute -top-28 -right-16 size-80 blur-3xl"
      element :veil, "absolute inset-0 opacity-70"

      # The rim: three blurred blobs in the frame's bottom 58%.
      element :rim, "pointer-events-none absolute inset-0 z-0 overflow-hidden rounded-2xl"
      element :glow, "absolute inset-x-0 bottom-0 h-[58%]"
      element :blob_primary, "absolute -bottom-10 h-32 w-88 blur-2xl"
      element :blob_secondary, "absolute -bottom-7 h-24 w-52 blur-2xl"
      element :blob_tertiary, "absolute -bottom-5 h-20 w-44 blur-xl"

      # The surface over the rim: its fill and shadow values are the
      # stylesheet's. Frosted while translucent or loading; the border
      # deepens while the field has focus.
      element :surface, "relative z-10 flex flex-col gap-2 rounded-2xl border border-border px-4 py-3 " \
                        "shadow-(--cult-ui-prompt-composer-shadow) " \
                        "transition-[background,backdrop-filter,border-color,box-shadow] duration-200 " \
                        "has-[textarea:focus]:border-ring/70 dark:has-[textarea:focus]:border-ring/45 " \
                        "group-data-[translucent=true]/cult-ui-prompt-composer:backdrop-blur-xl " \
                        "group-data-[translucent=true]/cult-ui-prompt-composer:backdrop-saturate-150 " \
                        "group-data-[loading=true]/cult-ui-prompt-composer:backdrop-blur-xl " \
                        "group-data-[loading=true]/cult-ui-prompt-composer:backdrop-saturate-150"

      element :row, "flex min-h-0 gap-3"
      # Passed to the avatar: a ring and a soft shadow in place of its border.
      element :avatar, "mt-0.5 shrink-0 border-0 shadow-sm shadow-foreground/10 ring-1 ring-foreground/10"
      element :field_box, "relative min-h-[7.5rem] min-w-0 flex-1"

      # The field. Its own placeholder is kept for assistive technology and
      # drawn transparent: the letters over it are what shows. Loading or
      # disabled, its text and caret are hidden.
      element :field, "w-full resize-none bg-transparent text-base leading-relaxed text-foreground antialiased " \
                      "caret-foreground outline-none placeholder:text-transparent " \
                      "group-data-[loading=true]/cult-ui-prompt-composer:text-transparent " \
                      "group-data-[loading=true]/cult-ui-prompt-composer:caret-transparent " \
                      "disabled:text-transparent disabled:caret-transparent"

      element :placeholder, "pointer-events-none absolute inset-x-0 top-0 flex flex-wrap content-start gap-x-0 pr-1 " \
                            "text-pretty text-muted-foreground " \
                            "group-data-[empty=false]/cult-ui-prompt-composer:hidden " \
                            "group-data-[loading=true]/cult-ui-prompt-composer:hidden"
      element :loading_line, "pointer-events-none absolute inset-x-0 top-0 flex flex-wrap content-start gap-x-0 pr-1 " \
                             "text-pretty text-muted-foreground " \
                             "group-data-[loading=false]/cult-ui-prompt-composer:hidden"
      element :loading_label, "sr-only group-data-[loading=false]/cult-ui-prompt-composer:hidden"
      element :letter, "inline-block whitespace-pre-wrap"

      element :footer, "flex items-center justify-end gap-2 border-t border-border/50 pt-2"
      element :trailing, "relative size-10 shrink-0"

      # The paperclip: Poetry's ghost button, a muted circle on a faint ring.
      element :attach, "size-10 min-h-10 min-w-10 shrink-0 rounded-full bg-muted text-muted-foreground " \
                       "shadow-sm shadow-foreground/10 ring-1 ring-foreground/10 " \
                       "transition-[background-color,color,transform] duration-150 ease-out " \
                       "hover:bg-accent hover:text-accent-foreground " \
                       "focus-visible:ring-2 focus-visible:ring-ring/35 " \
                       "enabled:active:scale-[0.96] motion-reduce:enabled:active:scale-100 disabled:opacity-40"

      # Send: Poetry's default button filling the slot, muted while disabled.
      element :send_slot, "absolute inset-0"
      element :send, "size-full min-h-10 min-w-10 rounded-full shadow-sm shadow-foreground/10 ring-1 ring-foreground/10 " \
                     "transition-[background-color,color,transform] duration-150 ease-out " \
                     "focus-visible:ring-2 focus-visible:ring-ring/35 " \
                     "enabled:active:scale-[0.96] motion-reduce:enabled:active:scale-100 " \
                     "disabled:bg-muted/80 disabled:text-muted-foreground"
      element :icon, "size-4 shrink-0"

      # The spinner's slot: the muted circle Send leaves while loading.
      element :spinner, "pointer-events-none absolute inset-0 flex items-center justify-center rounded-full bg-muted " \
                        "text-muted-foreground shadow-sm shadow-foreground/10 ring-1 ring-foreground/10"
      element :spinner_icon, "inline-flex origin-center animate-spin text-muted-foreground"
      element :spinner_svg, "size-4"
      element :spinner_track, "opacity-[0.22]"
    end
  end
end
