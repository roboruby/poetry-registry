# frozen_string_literal: true

module Community
  module CultUiHaloSearch
    # Style dictionary for the search. Layout, token borders and type are
    # classes here; the rim's colours and travel, the fill, the letters'
    # fade, the cleared text's blur, the crossfade between Clear and the
    # spinner and the shadow values are in the item's stylesheet, which
    # reads the root's data-loading, data-empty, data-translucent,
    # data-typing and data-deleting and focus in the field. The state
    # classes below key on the same attributes through the root's named
    # group.
    class Style < Poetry::Core::Style
      base "group/cult-ui-halo-search relative w-full max-w-2xl"

      # The 1px frame the rim shows through, around the pill.
      element :frame, "relative rounded-full p-px"

      # The rim: three blurred blobs in the frame's bottom half.
      element :rim, "pointer-events-none absolute inset-0 overflow-hidden rounded-full"
      element :glow, "absolute inset-x-0 bottom-0 h-1/2"
      element :blob_primary, "absolute -bottom-4 h-16 w-48 blur-xl"
      element :blob_secondary, "absolute -bottom-3 h-12 w-32 blur-lg"
      element :blob_tertiary, "absolute -bottom-2 h-10 w-24 blur-lg"

      # The pill over the rim: its fill and shadow values are the
      # stylesheet's. Frosted while translucent or loading; the border
      # deepens while the field has focus.
      element :surface, "relative flex items-center gap-3 rounded-full border border-border px-4 py-3 " \
                        "shadow-(--cult-ui-halo-search-shadow) " \
                        "transition-[background,backdrop-filter,border-color,box-shadow] duration-200 " \
                        "has-[input:focus]:border-ring/70 dark:has-[input:focus]:border-ring/45 " \
                        "group-data-[translucent=true]/cult-ui-halo-search:backdrop-blur-xl " \
                        "group-data-[translucent=true]/cult-ui-halo-search:backdrop-saturate-150 " \
                        "group-data-[loading=true]/cult-ui-halo-search:backdrop-blur-xl " \
                        "group-data-[loading=true]/cult-ui-halo-search:backdrop-saturate-150"

      # Passed to the avatar: a ring and a soft shadow in place of its border.
      element :avatar, "shrink-0 border-0 shadow-sm shadow-foreground/10 ring-1 ring-foreground/10"
      element :field_box, "relative min-w-0 flex-1"

      # The field. Its own placeholder is kept for assistive technology and
      # drawn transparent: the letters over it are what shows. Loading or
      # clearing, its text and caret are hidden.
      element :field, "w-full bg-transparent text-base text-foreground caret-foreground outline-none " \
                      "placeholder:text-transparent disabled:cursor-not-allowed " \
                      "group-data-[loading=true]/cult-ui-halo-search:text-transparent " \
                      "group-data-[loading=true]/cult-ui-halo-search:caret-transparent " \
                      "group-data-[deleting=true]/cult-ui-halo-search:text-transparent " \
                      "group-data-[deleting=true]/cult-ui-halo-search:caret-transparent"

      element :placeholder, "pointer-events-none absolute inset-0 flex items-center overflow-hidden text-muted-foreground " \
                            "group-data-[empty=false]/cult-ui-halo-search:hidden " \
                            "group-data-[loading=true]/cult-ui-halo-search:hidden " \
                            "group-data-[deleting=true]/cult-ui-halo-search:hidden"
      element :loading_line, "pointer-events-none absolute inset-0 flex items-center overflow-hidden text-muted-foreground " \
                             "group-data-[loading=false]/cult-ui-halo-search:hidden"
      element :loading_label, "sr-only group-data-[loading=false]/cult-ui-halo-search:hidden"
      element :letter, "inline-block whitespace-pre"

      # The cleared text, over the field, in the field's type.
      element :ghost, "pointer-events-none absolute inset-0 isolate overflow-hidden rounded-[4px]"
      element :ghost_clip, "absolute inset-y-0 left-0 flex w-fit max-w-full overflow-hidden"
      element :ghost_text, "relative z-10 flex h-full min-w-0 select-none items-center whitespace-pre text-base text-foreground"

      # The round slot at the field's end, there only while the field holds
      # text or a search runs.
      element :trailing, "relative size-6 shrink-0 " \
                         "group-data-[empty=true]/cult-ui-halo-search:group-data-[loading=false]/cult-ui-halo-search:hidden"

      # Clear: Poetry's ghost button as a muted chip on a faint ring.
      element :clear_slot, "absolute inset-0"
      element :clear, "size-6 min-h-6 min-w-6 rounded-full bg-muted text-muted-foreground " \
                      "shadow-sm shadow-foreground/10 ring-1 ring-foreground/10 " \
                      "transition-[background-color,color] duration-150 ease-out " \
                      "hover:bg-accent hover:text-accent-foreground " \
                      "focus-visible:ring-2 focus-visible:ring-ring/35"
      element :icon, "size-3.5 shrink-0"

      # The spinner's chip: the muted circle Clear leaves while loading.
      element :spinner, "pointer-events-none absolute inset-0 flex items-center justify-center rounded-full bg-muted " \
                        "text-muted-foreground shadow-sm shadow-foreground/10 ring-1 ring-foreground/10"
      element :spinner_icon, "inline-flex origin-center animate-spin text-muted-foreground"
      element :spinner_svg, "size-3.5"
      element :spinner_track, "opacity-[0.22]"
    end
  end
end
