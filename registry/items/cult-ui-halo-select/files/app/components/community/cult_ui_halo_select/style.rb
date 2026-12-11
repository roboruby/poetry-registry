# frozen_string_literal: true

module Community
  module CultUiHaloSelect
    # Style dictionary for the halo select. Layout, borders, focus and the
    # list's look are classes here; the rim's colours and travel, the
    # trigger's fill, the shadow values, the crossfade and the entrance are
    # in the item's stylesheet, which reads the root's state.
    class Style < Poetry::Core::Style
      base "relative inline-block w-max min-w-0 max-w-full"

      # The 1px frame the rim shows through, around the trigger.
      element :frame, "relative w-fit max-w-full rounded-xl p-px"

      # The rim: clipped to the frame's inner round (12px less the 1px frame).
      element :rim, "pointer-events-none absolute inset-0 overflow-hidden rounded-[11px]"
      element :glows, "absolute inset-0"
      element :glow_warm, "absolute inset-0 blur-2xl"
      element :glow_cool, "absolute inset-0 opacity-70 blur-xl dark:opacity-50"
      element :glow, "absolute inset-x-0 bottom-0 h-1/2"
      element :blob_primary, "absolute -bottom-4 h-16 w-48 blur-xl"
      element :blob_secondary, "absolute -bottom-3 h-12 w-32 blur-lg"
      element :blob_tertiary, "absolute -bottom-2 h-10 w-24 blur-lg"

      # Poetry's trigger, its theme's look outranked by these utilities.
      # Its own chevron (a direct child svg) gives way to the indicator.
      element :trigger, "group/select relative inline-flex h-auto min-h-11 min-w-34 max-w-[min(100%,20rem)] " \
                        "items-center justify-start gap-2 rounded-[11px] border border-(--cult-ui-halo-select-border) " \
                        "py-2 pr-2 pl-3 text-left text-sm whitespace-nowrap antialiased " \
                        "shadow-(--cult-ui-halo-select-shadow) outline-none " \
                        "transition-[background-color,backdrop-filter,border-color,box-shadow] duration-200 ease-out " \
                        "hover:border-ring/50 hover:shadow-(--cult-ui-halo-select-shadow-hover) dark:hover:border-ring/60 " \
                        "focus-visible:border-ring/80 focus-visible:ring-2 focus-visible:ring-ring/30 " \
                        "disabled:cursor-not-allowed disabled:opacity-50 [&>svg]:hidden"
      element :trigger_translucent, "backdrop-blur-xl backdrop-saturate-150"

      # The label spelled in glyph by glyph over the value after a pick.
      element :overlay, "pointer-events-none absolute inset-y-0 left-3 items-center text-foreground text-sm/relaxed"

      # The trailing thumb: a raised square holding the chevron, the check
      # or the spinner, one crossfading into the next.
      element :indicator, "relative order-last size-8 shrink-0"
      element :thumb, "pointer-events-none absolute inset-0 rounded-[6px] bg-background " \
                      "shadow-(--cult-ui-halo-select-thumb-shadow) ring-1 ring-foreground/8 dark:ring-foreground/12 " \
                      "group-hover/select:ring-2 group-hover/select:ring-ring/20"
      element :spinner, "absolute inset-0 flex items-center justify-center text-muted-foreground"
      element :spinner_turn, "inline-flex"
      element :spinner_icon, "size-3.5 text-current"
      element :spinner_track, "opacity-[0.22]"
      element :check, "absolute inset-0 flex items-center justify-center text-success"
      element :chevron, "absolute inset-0 flex items-center justify-center text-muted-foreground"
      element :chevron_turn, "inline-flex"
      element :icon, "size-3.5 text-current"

      # The list: Poetry's popup, which moves to the body while open, so
      # it carries the item's scope class with its look.
      element :content, "cult-ui-halo-select-content max-h-72 rounded-xl border border-(--cult-ui-halo-select-menu-border) " \
                        "bg-popover/95 shadow-(--cult-ui-halo-select-menu-shadow) ring-1 ring-foreground/8 " \
                        "dark:ring-foreground/12"
      element :item, "min-h-11 gap-2 rounded-lg py-2.5 pr-8 pl-2.5 text-foreground text-sm antialiased " \
                     "transition-[background-color,color,box-shadow] duration-150 ease-out " \
                     "focus:bg-accent focus:text-accent-foreground focus:shadow-[inset_0_1px_0_rgba(255,255,255,0.06)] " \
                     "dark:focus:shadow-[inset_0_1px_0_rgba(255,255,255,0.04)]"
      element :item_label, "block min-w-0 truncate"

      # The list's one row when it has no options: a message that cannot be chosen.
      element :empty_item, "justify-center px-3 py-6 text-muted-foreground text-sm"
      element :empty, "block flex-1 text-center"
    end
  end
end
