# frozen_string_literal: true

module Community
  module LiquidGlassPopover
    # Style dictionary for the glass popover, laid over Poetry's. The root
    # lays out as its contents, so the button sits in the page as the
    # original's does. The trigger is the original's: 48 px tall, 15 px
    # medium text, padding 20, gap 8, 16 px icons, a pill of clear glass
    # whose look before the glass draws is a translucent fill and a
    # hairline, with its text following the tone of the glass; it undoes
    # what Poetry's ghost button would change in the glass (a transition
    # that lags the scale the glass writes, upper case and tracking, a nudge
    # down on press, a ring the glass's ready rule drops: the focus mark is
    # an outline). The panel is the original's (288 px wide, 26 px corners,
    # 16 px padding, 15 px text in the tone of the glass), frosted until the
    # glass draws: the popover colour at 86%, a hairline and a 16 px
    # backdrop blur, with the card's shadow from the item's stylesheet. Its
    # content is a column 12 px apart: a 16 px semibold title, a 14 px
    # description at 70%, and the closes, 40 px capsules of 14 px semibold
    # text in the panel's own ink at 10% (quiet) or the theme's primary
    # (solid).
    class Style < Poetry::Core::Style
      # Text on the glass, following the tone it ends up (the core's map).
      TONE = "data-[liquid-glass-tone=dark]:text-background dark:data-[liquid-glass-tone=dark]:text-foreground " \
             "data-[liquid-glass-tone=light]:text-foreground dark:data-[liquid-glass-tone=light]:text-background"

      base "contents"

      element :trigger, "h-12 shrink-0 cursor-pointer gap-2 rounded-full border border-foreground/10 bg-background/60 " \
                        "px-5 py-0 text-[15px] font-medium whitespace-nowrap text-foreground select-none normal-case " \
                        "tracking-normal transition-none active:translate-y-0 dark:border-foreground/15 " \
                        "dark:bg-foreground/10 #{TONE} [&_svg]:size-4 [&_svg]:shrink-0 focus-visible:ring-0 " \
                        "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-solid " \
                        "focus-visible:outline-ring disabled:pointer-events-auto disabled:cursor-not-allowed " \
                        "disabled:opacity-40"

      element :label, "inline-flex items-center gap-[inherit]"

      element :content, "liquid-glass-popover-content w-72 max-w-[calc(100vw-1rem)] rounded-[26px] border " \
                        "border-foreground/10 bg-popover/86 p-4 text-[15px] text-foreground backdrop-blur-[16px] " \
                        "dark:border-foreground/15 #{TONE}"

      # The original's classes that lay the panel over its button (OVER_CENTER and OVER_EDGE in
      # glass_popup.js): pulled back by the button's height (--anchor-height, which Poetry's
      # popper writes), and by half of its own when centred.
      element :over_center, "data-[side=bottom]:-translate-y-1/2 data-[side=top]:translate-y-1/2 " \
                            "data-[side=bottom]:[transform:translateY(calc(var(--anchor-height)*-0.5))] " \
                            "data-[side=top]:[transform:translateY(calc(var(--anchor-height)*0.5))]"

      element :over_edge, "data-[side=bottom]:[transform:translateY(calc(var(--anchor-height)*-1))] " \
                          "data-[side=top]:[transform:translateY(var(--anchor-height))]"

      element :list, "flex flex-col gap-3"

      element :title, "px-1 text-base font-semibold tracking-tight"

      element :description, "-mt-2 px-1 text-sm leading-relaxed opacity-70"

      element :close, "h-10 shrink-0 cursor-pointer gap-2 rounded-full px-5 py-0 text-sm font-semibold whitespace-nowrap " \
                      "select-none normal-case tracking-normal shadow-none transition-[background-color,scale] " \
                      "duration-150 active:translate-y-0 active:scale-[0.97] motion-reduce:active:scale-100 " \
                      "focus-visible:ring-0 focus-visible:outline-2 focus-visible:outline-offset-2 " \
                      "focus-visible:outline-solid focus-visible:outline-ring disabled:pointer-events-auto " \
                      "disabled:cursor-not-allowed disabled:opacity-40 [&_svg]:size-4 [&_svg]:shrink-0"
      element :close_quiet, "bg-current/10 hover:bg-current/15 hover:text-inherit"
      element :close_solid, "bg-primary text-primary-foreground hover:bg-primary hover:text-primary-foreground " \
                            "hover:brightness-95 dark:hover:brightness-110"
    end
  end
end
