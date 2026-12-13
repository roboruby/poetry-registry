# frozen_string_literal: true

module Community
  module LiquidGlassButtonGroup
    # Style dictionary for the glass button group. A group is one body of
    # glass: a pill side by side, or stacked with corners concentric with
    # its items (an item's half height plus the padding), semibold, on one
    # line. Tinted glass is white unless the caller's class brings its own
    # background (the page's background colour in light, the foreground in
    # dark, so it stays white in both schemes); clear glass wears the core's
    # look until the glass draws. A group of groups is only a row (or a
    # stack) with space between its bodies.
    #
    # Items are Poetry's ghost button with no fill of their own, under the
    # pointer either: the glass answers for the whole group. They undo what
    # a theme's button rule would change (upper case and tracking, its
    # weight, a nudge down on press, a transition, a ring) and wear the
    # original's sizes; the focus mark is an outline in the ring colour. A
    # disabled item fades and lets the pointer through to the glass. An
    # item that shows its word (reveal:) is square at rest: the item's
    # stylesheet opens its padding and its word together.
    class Style < Poetry::Core::Style
      # Tinted glass with no background class of the caller's: white, in light and dark.
      WHITE = "bg-background text-foreground dark:bg-foreground dark:text-background"

      # A group of groups: its bodies side by side (or stacked) with space between them.
      ROW = {
        horizontal: "inline-flex shrink-0 items-center gap-2",
        vertical: "inline-flex shrink-0 flex-col items-stretch gap-2"
      }.freeze

      # An item (and a text) at each size: its height, padding, type and icons.
      ITEM_SIZES = {
        sm: "h-7 min-w-7 gap-1.5 px-3 text-[13px] [&_svg]:size-3.5",
        md: "h-8 min-w-8 gap-2 px-3.5 text-sm [&_svg]:size-4",
        lg: "h-10 min-w-10 gap-2 px-4.5 text-[15px] [&_svg]:size-[18px]"
      }.freeze

      # An item that shows its word: the padding it opens to, and the space between its icon and word.
      REVEAL_SIZES = {
        sm: "[--community-liquid-glass-button-group-pad:12px] [--liquid-glass-gap:6px]",
        md: "[--community-liquid-glass-button-group-pad:14px] [--liquid-glass-gap:8px]",
        lg: "[--community-liquid-glass-button-group-pad:18px] [--liquid-glass-gap:8px]"
      }.freeze

      # A separator in a row is half an item tall.
      RULES = { sm: "data-vertical:h-3.5", md: "data-vertical:h-4", lg: "data-vertical:h-5" }.freeze

      base "inline-flex shrink-0 font-semibold whitespace-nowrap select-none"

      variant :orientation, {
        horizontal: "items-center rounded-full",
        vertical: "flex-col items-stretch"
      }

      variant :size, {
        sm: "p-0.5",
        md: "p-1",
        lg: "p-1"
      }

      variant :material, {
        tinted: "",
        clear: Community::LiquidGlassLiquidGlass::Component.host_class(material: :clear)
      }

      compound({ orientation: :vertical, size: :sm }, "rounded-[16px]")
      compound({ orientation: :vertical, size: :md }, "rounded-[20px]")
      compound({ orientation: :vertical, size: :lg }, "rounded-[24px]")

      element :item, "cursor-pointer rounded-full py-0 [font-weight:inherit] normal-case tracking-normal " \
                     "transition-none active:translate-y-0 hover:bg-transparent hover:text-inherit " \
                     "dark:hover:bg-transparent aria-expanded:bg-transparent [&_svg]:shrink-0 " \
                     "focus-visible:ring-0 focus-visible:outline-2 focus-visible:outline-offset-0 " \
                     "focus-visible:outline-solid focus-visible:outline-ring aria-disabled:pointer-events-none " \
                     "aria-disabled:cursor-not-allowed aria-disabled:opacity-40"
      # The item that shows its word: its stylesheet hook.
      element :reveal_item, "liquid-glass-button-group-reveal"
      element :icon, "flex shrink-0 items-center"
      element :label, ""
      element :reveal, "inline-flex items-center"
      element :word, ""
      element :word_text, "block w-max ps-[var(--liquid-glass-gap,0.5em)] whitespace-nowrap"
      element :separator, "bg-current opacity-20 data-vertical:mx-0.5 data-vertical:w-px data-vertical:self-center " \
                          "data-horizontal:mx-2.5 data-horizontal:my-0.5 data-horizontal:h-px data-horizontal:w-auto"
      element :text, "inline-flex shrink-0 items-center justify-center font-medium opacity-70 [&_svg]:shrink-0"
    end
  end
end
