# frozen_string_literal: true

module Community
  module LiquidGlassSearch
    # Style dictionary for the glass search field: a wrapper 20rem wide
    # unless the caller's class gives a w-* (the merge lets it replace
    # w-80), always 48 px tall, with the glass laid over it and growing down
    # over what lies below (raised while open). The glass wears its look
    # before it draws, which stays without WebGL2: the card's colour at 70 %,
    # a hairline, a small shadow and a backdrop blur, with its text
    # following the tone the glass ends up. Everything inside takes the
    # glass's text colour at the original's shares (bg-current/10 for the
    # chips and the highlight, opacity for the quieter text). The droplets'
    # motion, the text's room and the placeholder's flow are the item's
    # stylesheet.
    class Style < Poetry::Core::Style
      # The look before the glass draws, and the text on the glass once it does.
      CLEAR = "border border-foreground/10 bg-card/70 text-foreground shadow-sm backdrop-blur-md " \
              "dark:border-foreground/15 " \
              "data-[liquid-glass-tone=dark]:text-background dark:data-[liquid-glass-tone=dark]:text-foreground " \
              "data-[liquid-glass-tone=light]:text-foreground dark:data-[liquid-glass-tone=light]:text-background"

      # A layer's chip: in the field (the chosen one) and under it (those that answered).
      CHIP = "inline-flex h-7 shrink-0 cursor-pointer items-center gap-1.5 rounded-full bg-current/10 pr-2.5 pl-2 " \
             "text-[13px] font-medium whitespace-nowrap outline-none select-none hover:bg-current/15 " \
             "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-solid " \
             "focus-visible:outline-ring [&_svg]:size-3.5 [&_svg]:shrink-0"

      base "group/liquid-glass-search relative h-12 w-80 max-w-full data-[state=open]:z-20 data-leaving:z-20"

      # The glass: its height rides the controller's spring (a field rendered open is as tall as its content).
      element :field, "absolute inset-x-0 top-0 h-12 cursor-text rounded-[24px] text-[16px] " \
                      "group-data-[state=open]/liquid-glass-search:h-auto #{CLEAR}"
      element :clip, "relative h-12 overflow-clip rounded-[inherit] group-data-[state=open]/liquid-glass-search:h-auto"
      # The field's line; its right padding (the droplets' room) is the stylesheet's.
      element :row, "flex h-12 items-center gap-2.5 pl-4"
      element :lens, "size-[18px] shrink-0 opacity-60"
      element :chosen, CHIP
      element :room, "relative h-full min-w-0 flex-1"
      element :input, "relative h-full w-full min-w-0 bg-transparent p-0 font-medium outline-none placeholder:text-transparent"
      element :placeholder, "pointer-events-none absolute inset-0 flex items-center overflow-hidden whitespace-pre text-current/50"
      element :sizer, "invisible absolute"
      element :still, ""
      element :flow, "flex w-max"
      # The flowing placeholder's two copies, 40 px apart.
      element :flow_copy, "pr-10"
      element :completion, "pointer-events-none absolute inset-0 flex items-center overflow-hidden font-medium whitespace-pre"
      element :typed, "invisible"
      element :rest, "rounded-[5px] bg-current/15"
      element :origin, "truncate font-normal opacity-50"
      element :best, "grid size-6 shrink-0 place-items-center [&_svg]:size-5"
      element :body, ""
      element :separator, "mx-4 h-px bg-current/10"
      element :chips, "flex gap-1.5 overflow-x-auto px-3 pt-2.5 [scrollbar-width:none]"
      element :chip, CHIP
      element :list, "max-h-[min(20rem,60vh)] overflow-y-auto overscroll-contain outline-none data-filled:p-1.5"
      element :empty, "px-4 py-6 text-center text-sm opacity-60"
      element :leaving, "max-h-[min(20rem,60vh)] overflow-hidden p-1.5"
      # A row: the highlight is a tint of the glass's text colour.
      element :item, "flex min-h-11 cursor-pointer items-center gap-3 rounded-2xl px-2.5 py-1.5 outline-none select-none " \
                     "data-disabled:cursor-not-allowed data-disabled:opacity-40 data-highlighted:bg-current/10"
      element :icon, "grid size-7 shrink-0 place-items-center [&_svg]:size-5"
      element :text, "min-w-0 flex-1"
      element :label, "block truncate text-[15px] leading-5 font-medium"
      element :description, "block truncate text-xs leading-4 opacity-60"
      # A row's layer, shown while every layer is looked in.
      element :source, "shrink-0 pr-1 text-xs opacity-50 group-data-chosen/liquid-glass-search:hidden"
      # A droplet: as tall as the field, at its end; where it rides is the stylesheet's.
      element :drop, "absolute top-0 grid size-12 cursor-pointer place-items-center rounded-full outline-none " \
                     "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-solid " \
                     "focus-visible:outline-ring [&_svg]:size-5"
      # Its place, by its index from the field's end: 56 px apart (48 px and the 8 px gap).
      element :drop_0, "right-0"
      element :drop_1, "right-14"
      element :drop_2, "right-28"
      element :drop_3, "right-42"
      # Without the glass, the droplet is a frosted circle of its own.
      element :drop_fallback, "absolute inset-0 -z-10 rounded-full border border-foreground/10 bg-card/70 backdrop-blur-md " \
                              "dark:border-foreground/15"
      element :drop_icon, "grid place-items-center"
      element :status, "sr-only"
      element :layer_template, ""
      element :item_template, ""
    end
  end
end
