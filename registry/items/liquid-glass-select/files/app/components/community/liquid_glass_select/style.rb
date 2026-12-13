# frozen_string_literal: true

module Community
  module LiquidGlassSelect
    # Style dictionary for the glass select, laid over Poetry's. The field
    # is the original's: 16rem wide, the label 8 px above the button. The
    # trigger is a 48 px pill of clear glass, 15 px medium text, padded 20
    # px before and 16 after, its chevron at 60%; before the glass draws it
    # is a translucent fill and a hairline, its text following the tone of
    # the glass. It undoes what Poetry's select trigger would change in the
    # glass: its small height, shadow, muted placeholder and ring (the glass's
    # ready rule drops box shadows: the focus mark is an outline). The list's
    # pane is the original's (24 px corners, 6 px padding, 15 px text in
    # the tone of the glass, 12 px below the button and as wide as it),
    # frosted until the glass draws: the popover colour at 86%, a hairline
    # and a 16 px backdrop blur, with the card's shadow from the item's
    # stylesheet, which also lays out the listbox. Options are 40 px rows
    # with 16 px corners, lit by the current colour where focus is, the
    # chosen one semibold and a disabled one at 40%; Poetry's check mark is
    # not shown, as the original shows none.
    class Style < Poetry::Core::Style
      # Text on the glass, following the tone it ends up (the core's map).
      TONE = "data-[liquid-glass-tone=dark]:text-background dark:data-[liquid-glass-tone=dark]:text-foreground " \
             "data-[liquid-glass-tone=light]:text-foreground dark:data-[liquid-glass-tone=light]:text-background"

      base "flex w-64 min-w-0 flex-col gap-2"

      element :label, "text-foreground"

      element :trigger, "relative isolate h-12 w-full cursor-pointer gap-2 rounded-full border border-foreground/10 " \
                        "bg-background/60 py-0 pr-4 pl-5 text-[15px] font-medium text-foreground shadow-none " \
                        "select-none dark:border-foreground/15 dark:bg-foreground/10 #{TONE} " \
                        "[&_svg]:size-4 [&_svg]:text-current [&_svg]:opacity-60 focus-visible:ring-0 " \
                        "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-solid " \
                        "focus-visible:outline-ring disabled:cursor-not-allowed disabled:opacity-40"

      element :content, "liquid-glass-select-content translate-x-0 translate-y-0 rounded-3xl border " \
                        "border-foreground/10 bg-popover/86 p-1.5 text-[15px] text-foreground " \
                        "backdrop-blur-[16px] dark:border-foreground/15 #{TONE}"

      element :item, "h-10 cursor-pointer rounded-2xl px-3.5 py-0 [font-size:inherit] font-medium select-none " \
                     "focus:bg-current/8 focus:text-current dark:focus:bg-current/12 data-selected:font-semibold " \
                     "data-disabled:pointer-events-auto data-disabled:cursor-not-allowed data-disabled:opacity-40 " \
                     "*:data-[slot=select-item-indicator]:hidden"
    end
  end
end
