# frozen_string_literal: true

module Community
  module LiquidGlassMenu
    # Style dictionary for the glass menu, laid over Poetry's dropdown menu.
    # The root and Poetry's menu lay out as their contents, so the button
    # sits in the page as the original's does. The trigger is the
    # original's: a 48 px pill of 15 px medium text with 20 px padding and
    # 16 px icons, clear glass whose look before the glass draws is a
    # translucent fill and a hairline, its text following the tone of the
    # glass; it undoes what Poetry's ghost button would change in the glass
    # (a transition that lags the scale the glass writes, upper case and
    # tracking, a nudge down on press, a ring the glass's ready rule drops:
    # the focus mark is an outline). The menu's pane is the original's (at
    # least 176 px wide, 24 px corners, 6 px padding, 15 px text in the
    # tone of the glass), frosted until the glass draws: the popover colour
    # at 86%, a hairline and a 16 px backdrop blur, with the card's shadow
    # from the item's stylesheet. Rows are 40 px with 16 px corners, lit by
    # the current colour where focus is; a group's label is quiet 12 px
    # text, the separator a hairline of the current colour. A submenu's
    # pane has the same words and fades and scales in where it lies, its
    # look the card it wears.
    class Style < Poetry::Core::Style
      # Text on the glass, following the tone it ends up (the core's map).
      TONE = "data-[liquid-glass-tone=dark]:text-background dark:data-[liquid-glass-tone=dark]:text-foreground " \
             "data-[liquid-glass-tone=light]:text-foreground dark:data-[liquid-glass-tone=light]:text-background"

      # One row: an action, a checkbox, a radio or a submenu's trigger.
      ROW = "h-10 cursor-pointer gap-2.5 rounded-2xl px-3.5 py-0 [font-size:inherit] font-medium whitespace-nowrap " \
            "focus:bg-current/10 focus:text-current data-highlighted:bg-current/10 data-disabled:cursor-not-allowed " \
            "[&>svg]:size-4 [&_svg]:text-current"

      base "contents"

      element :menu, "contents"

      element :trigger, "h-12 cursor-pointer gap-2 rounded-full border border-foreground/10 bg-background/60 px-5 py-0 " \
                        "text-[15px] font-medium whitespace-nowrap text-foreground select-none normal-case tracking-normal " \
                        "transition-none active:translate-y-0 dark:border-foreground/15 dark:bg-foreground/10 #{TONE} " \
                        "[&_svg]:size-4 [&_svg]:shrink-0 focus-visible:ring-0 focus-visible:outline-2 " \
                        "focus-visible:outline-offset-2 focus-visible:outline-solid focus-visible:outline-ring " \
                        "disabled:pointer-events-auto disabled:cursor-not-allowed disabled:opacity-40"

      element :label, "inline-flex items-center gap-[inherit]"

      element :content, "liquid-glass-menu-content w-auto min-w-44 rounded-3xl border border-foreground/10 bg-popover/86 " \
                        "p-1.5 text-[15px] text-foreground backdrop-blur-[16px] dark:border-foreground/15 #{TONE}"

      element :list, "flex flex-col"

      element :group, "flex flex-col"

      element :item, "#{ROW} data-[variant=destructive]:text-destructive data-[variant=destructive]:focus:text-destructive"

      # Checkbox and radio rows, their mark at the end (placed by the item's stylesheet).
      element :choice, "liquid-glass-menu-choice #{ROW}"

      element :sub_trigger, "#{ROW} data-popup-open:bg-current/10 [&>svg:last-child]:opacity-50 " \
                            "rtl:[&>svg:last-child]:-scale-x-100"

      element :heading, "px-3.5 pt-2 pb-1 text-xs font-medium opacity-55 select-none"

      element :separator, "mx-3.5 my-1 h-px shrink-0 bg-current/15"

      element :sub_content, "liquid-glass-menu-sub-content min-w-44 rounded-3xl p-1.5 text-[15px] text-foreground " \
                            "outline-none overflow-visible! animate-none shadow-none origin-(--transform-origin) " \
                            "transition-[opacity,scale] duration-150 ease-[cubic-bezier(0.23,1,0.32,1)] " \
                            "data-ending-style:duration-100 data-ending-style:scale-[0.97] data-ending-style:opacity-0 " \
                            "data-starting-style:scale-[0.97] data-starting-style:opacity-0 motion-reduce:scale-100! #{TONE}"

      # The template of the card a submenu wears, and the card's corners (the submenu's).
      element :card, ""
      element :card_corners, "rounded-3xl"
    end
  end
end
