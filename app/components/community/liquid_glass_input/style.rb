# frozen_string_literal: true

module Community
  module LiquidGlassInput
    # Style dictionary for the glass field, laid over Poetry's input group
    # and input. A pill 18rem wide unless the caller's class gives a w-*
    # (the merge lets it replace w-72), and the original's three sizes:
    # height, padding, type and icons. Its text is 16 px on a phone at
    # every size, or iOS zooms the page in on focus. Clear glass wears its
    # look before the glass draws, which stays without WebGL2: the card's
    # colour at 70 %, a hairline, a small shadow and a backdrop blur, with
    # its text following the tone the glass ends up. Tinted glass wears
    # only the caller's bg-* class. The input inside drops the theme's
    # padding, size and colours and inherits the field's; the addons are
    # the original's start and end, at 60 % of the text's colour. The
    # droplet's room and the cross's blur are the item's stylesheet.
    class Style < Poetry::Core::Style
      # The look before the glass draws, and the text on the glass once it does.
      CLEAR = "border border-foreground/10 bg-card/70 text-foreground shadow-sm backdrop-blur-md " \
              "dark:border-foreground/15 " \
              "data-[liquid-glass-tone=dark]:text-background dark:data-[liquid-glass-tone=dark]:text-foreground " \
              "data-[liquid-glass-tone=light]:text-foreground dark:data-[liquid-glass-tone=light]:text-background"

      base "group/liquid-glass-input inline-flex w-72 max-w-full shrink-0 cursor-text items-center gap-2 rounded-full " \
           "has-[input:disabled]:cursor-not-allowed has-[input:disabled]:opacity-40"

      variant :material, {
        clear: CLEAR,
        tinted: "border-transparent shadow-none"
      }

      variant :size, {
        sm: "h-8 px-3 text-[16px] sm:text-[13px] [&_svg]:size-3.5",
        md: "h-10 px-4 text-[16px] sm:text-sm [&_svg]:size-4",
        lg: "h-12 px-[18px] text-[16px] [&_svg]:size-[18px]"
      }

      # The native input: the theme's field chrome off, the field's type and colour on.
      element :input, "cn-input-group-input h-full min-w-0 flex-1 bg-transparent px-0 py-0 font-medium [font-size:inherit] " \
                      "outline-none placeholder:font-normal placeholder:text-current/50 disabled:cursor-not-allowed " \
                      "disabled:opacity-100"
      # start: and end:, over Poetry's addon.
      element :addon, "shrink-0 gap-2 px-0 py-0 font-normal whitespace-nowrap text-current opacity-60 [font-size:inherit]"
      # The room the droplet takes from the text: its width is the stylesheet's.
      element :room, "-ml-2 shrink-0"
      # The clear button, as wide and tall as the field, at its outer end (past the clear look's 1px border).
      element :clear, "absolute top-1/2 -right-px grid -translate-y-1/2 cursor-pointer place-items-center rounded-full " \
                      "outline-none in-data-[material=tinted]:right-0 focus-visible:outline-2 " \
                      "focus-visible:outline-offset-2 focus-visible:outline-solid focus-visible:outline-ring"
      element :clear_sm, "size-8"
      element :clear_md, "size-10"
      element :clear_lg, "size-12"
      element :cross, "grid place-items-center"
      # The messages float under the field and take no room: 8 px below it, past its 1 px border.
      element :errors, "pointer-events-none absolute inset-x-0 top-full mt-[9px]"
      element :error, "relative h-0"
      element :message, "sr-only"
      element :pills, "pointer-events-none absolute inset-x-0 top-1 z-10 grid justify-items-center"
      # The pill: its colours are the stylesheet's (a class of the caller's wins), its frost a utility.
      element :pill, "[grid-area:1/1] rounded-full px-3.5 py-1.5 text-sm leading-5 tracking-[0.02em] whitespace-nowrap " \
                     "backdrop-blur-[3px]"
    end
  end
end
