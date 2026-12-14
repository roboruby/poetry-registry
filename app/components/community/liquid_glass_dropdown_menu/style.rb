# frozen_string_literal: true

module Community
  module LiquidGlassDropdownMenu
    # Style dictionary for the glass dropdown menu, laid over Poetry's.
    # The root lays out as its contents, so the button sits in the page as
    # the original's does. The trigger is the original's: the glass
    # button's md size (40 px, 14 px semibold, padding 20, gap 8, 16 px
    # icons), a pill of clear glass whose look before the glass draws is a
    # translucent fill and a hairline, with its text following the tone of
    # the glass; it undoes what Poetry's ghost button would change in the
    # glass (a transition that lags the scale the glass writes, upper case
    # and tracking, a nudge down on press, a ring the glass's ready rule
    # drops: the focus mark is an outline). The list's pane is the
    # original's (at least 176 px wide, 24 px corners, 6 px padding, 15 px
    # text in the tone of the glass), frosted until the glass draws: the
    # popover colour at 86%, a hairline and a 16 px backdrop blur, with the
    # card's shadow from the item's stylesheet. Items are 40 px rows with
    # 16 px corners, lit by the current colour where focus is, a
    # destructive one in the red that reads on the tone of the glass; the
    # separator is a hairline of the current colour.
    class Style < Poetry::Core::Style
      # Text on the glass, following the tone it ends up (the core's map).
      TONE = "data-[liquid-glass-tone=dark]:text-background dark:data-[liquid-glass-tone=dark]:text-foreground " \
             "data-[liquid-glass-tone=light]:text-foreground dark:data-[liquid-glass-tone=light]:text-background"

      # The red of a destructive row, set on the list's pane by the tone of its glass, as the
      # original keys red-600 on light glass and red-400 on dark: the theme's --destructive where the
      # tone matches the page's scheme or is not known yet; where it does not (dark glass on a light
      # page, light glass on a dark one), the theme's red moved in lightness, chroma and hue by the
      # step between the default theme's two (red-600 and red-400), which lands on the other scheme's.
      DESTRUCTIVE = "[--liquid-glass-dropdown-menu-destructive:var(--destructive)] " \
                    "not-dark:data-[liquid-glass-tone=dark]:[--liquid-glass-dropdown-menu-destructive:oklch(from_var(--destructive)_calc(l*1.22)_calc(c*0.78)_calc(h-5.1))] " \
                    "dark:data-[liquid-glass-tone=light]:[--liquid-glass-dropdown-menu-destructive:oklch(from_var(--destructive)_calc(l*0.82)_calc(c*1.28)_calc(h+5.1))]"

      base "contents"

      element :trigger, "h-10 cursor-pointer gap-2 rounded-full border border-foreground/10 bg-background/60 px-5 py-0 " \
                        "text-sm font-semibold whitespace-nowrap text-foreground select-none normal-case tracking-normal " \
                        "transition-none active:translate-y-0 dark:border-foreground/15 dark:bg-foreground/10 #{TONE} " \
                        "[&_svg]:size-4 [&_svg]:shrink-0 focus-visible:ring-0 focus-visible:outline-2 " \
                        "focus-visible:outline-offset-2 focus-visible:outline-solid focus-visible:outline-ring " \
                        "disabled:pointer-events-auto disabled:cursor-not-allowed disabled:opacity-40"

      element :label, "inline-flex items-center gap-[inherit]"

      element :content, "liquid-glass-dropdown-menu-content w-auto min-w-44 rounded-3xl border border-foreground/10 " \
                        "bg-popover/86 p-1.5 text-[15px] text-foreground backdrop-blur-[16px] dark:border-foreground/15 " \
                        "#{TONE} #{DESTRUCTIVE}"

      # The original's classes that lay the menu over its button (OVER_CENTER and OVER_EDGE in
      # glass_popup.js): pulled back by the button's height (--anchor-height, which Poetry's
      # popper writes), and by half of its own when centred.
      element :over_center, "data-[side=bottom]:-translate-y-1/2 data-[side=top]:translate-y-1/2 " \
                            "data-[side=bottom]:[transform:translateY(calc(var(--anchor-height)*-0.5))] " \
                            "data-[side=top]:[transform:translateY(calc(var(--anchor-height)*0.5))]"

      element :over_edge, "data-[side=bottom]:[transform:translateY(calc(var(--anchor-height)*-1))] " \
                          "data-[side=top]:[transform:translateY(var(--anchor-height))]"

      element :list, "flex flex-col"

      # A destructive item takes the pane's red as its own --destructive, so its words, its icon
      # (red in Poetry's theme rule) and its focus all follow the glass.
      element :item, "h-10 cursor-pointer gap-2.5 rounded-2xl px-3.5 py-0 [font-size:inherit] font-medium " \
                     "whitespace-nowrap focus:bg-current/10 focus:text-current data-highlighted:bg-current/10 " \
                     "data-[variant=destructive]:[--destructive:var(--liquid-glass-dropdown-menu-destructive)] " \
                     "data-[variant=destructive]:text-destructive data-[variant=destructive]:focus:text-destructive " \
                     "data-disabled:cursor-not-allowed [&_svg]:size-4 [&_svg]:text-current"

      element :separator, "mx-3.5 my-1 h-px shrink-0 bg-current/15"
    end
  end
end
