# frozen_string_literal: true

module Community
  module LiquidGlassDialog
    # Style dictionary for the glass dialog. The pane is Poetry's <dialog>
    # (its content_class): no fill, border or shadow of its own, as the glass
    # behind its content is the look; 28rem wide at most (20rem for an
    # alert), never a scroll box (the glass is drawn a little past its edge),
    # a column with the title 22 px in from the edge and corners of 38 px.
    # Its text follows the tone the glass ends up, as the card's does. The
    # item's css lays out Poetry's header, title, description and footer
    # inside it, and runs its motion. The answers are capsules over Poetry's
    # ghost button: the theme's primary for the main answer, the
    # destructive colour in words for a destructive one, and for every
    # other answer the pane's own ink at 10%. Their focus mark is an outline.
    class Style < Poetry::Core::Style
      PANE = "h-fit max-h-[calc(100dvh-2rem)] max-w-none open:flex flex-col gap-4 overflow-visible rounded-[38px] " \
             "border-0 bg-transparent px-[22px] pt-[23px] pb-3.5 text-[15px] text-foreground shadow-none outline-none " \
             "has-[>[data-liquid-glass-tone=dark]]:text-background " \
             "dark:has-[>[data-liquid-glass-tone=dark]]:text-foreground " \
             "has-[>[data-liquid-glass-tone=light]]:text-foreground " \
             "dark:has-[>[data-liquid-glass-tone=light]]:text-background"

      element :pane, "#{PANE} w-[min(28rem,calc(100%-2rem))]"
      element :alert_pane, "#{PANE} w-[min(20rem,calc(100%-2rem))]"

      # The pane's glass fills it from behind; its deeper shadow sits under the card's own.
      element :glass, "absolute inset-0 -z-1 rounded-[inherit]"
      element :shadow, "pointer-events-none absolute inset-0 -z-3 rounded-[inherit] shadow-[0_28px_70px_rgb(0_0_0/0.16)]"

      element :icon, "-order-1 -mb-1 flex size-12 shrink-0 items-center justify-center rounded-full bg-current/8 " \
                     "[&_svg]:size-6 [&_svg]:shrink-0"

      element :close, "h-12 min-w-0 cursor-pointer gap-2 rounded-full px-5 py-0 text-[15px] font-semibold normal-case " \
                      "tracking-normal shadow-none transition-[background-color,scale] duration-150 " \
                      "focus-visible:ring-0 focus-visible:outline-2 focus-visible:outline-offset-2 " \
                      "focus-visible:outline-solid focus-visible:outline-ring disabled:pointer-events-auto " \
                      "disabled:cursor-not-allowed disabled:opacity-40 [&_svg]:size-4"
      element :close_quiet, "bg-current/10 hover:bg-current/15 hover:text-inherit"
      element :close_solid, "bg-primary text-primary-foreground hover:bg-primary hover:text-primary-foreground " \
                            "hover:brightness-95 dark:hover:brightness-110"
      element :close_destructive, "bg-foreground/10 text-[oklch(from_var(--destructive)_calc(l*0.85)_c_h)] " \
                                  "hover:bg-foreground/15 hover:text-[oklch(from_var(--destructive)_calc(l*0.85)_c_h)] " \
                                  "dark:text-destructive dark:hover:text-destructive"
    end
  end
end
