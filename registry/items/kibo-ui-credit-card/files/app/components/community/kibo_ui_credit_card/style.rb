# frozen_string_literal: true

module Community
  module KiboUiCreditCard
    # The card's classes: a box at a real card's proportions that sets a
    # container for the sizes inside it and a perspective for the turn.
    # The flipper turns half way round on hover, on keyboard focus and when
    # the controller marks it flipped, and eases for 700ms unless motion is
    # reduced. The faces hide their backs so only the one facing shows; the
    # back sits turned half round on the flipper. The text is the page's
    # background colour, which reads on the faces' foreground fill in both
    # schemes.
    class Style < Poetry::Core::Style
      base "group/kibo-ui-credit-card @container perspective-distant aspect-[8560/5398] w-full max-w-96 text-background"

      element :flipper, "h-full w-full rounded-lg @xs:rounded-2xl transform-3d transition duration-700 ease-in-out " \
                        "outline-none motion-reduce:transition-none " \
                        "group-hover/kibo-ui-credit-card:-rotate-y-180 group-hover/kibo-ui-credit-card:shadow-lg " \
                        "focus-visible:-rotate-y-180 focus-visible:shadow-lg focus-visible:outline-2 " \
                        "focus-visible:outline-offset-2 focus-visible:outline-ring " \
                        "data-flipped:-rotate-y-180 data-flipped:shadow-lg"
      element :front, "backface-hidden absolute inset-0 flex overflow-hidden rounded-lg @xs:rounded-2xl bg-foreground/90"
      element :back, "backface-hidden absolute inset-0 flex overflow-hidden rounded-lg @xs:rounded-2xl bg-foreground/90"
      element :back_flipped, "rotate-y-180"
      element :front_inner, "relative m-5 flex-1"
      element :back_inner, "relative m-4 flex-1"
      element :chip, "absolute top-1/2 left-0 w-1/6 shrink-0 -translate-y-1/2 rounded-[18%] text-black"
      element :logo, "absolute top-0 right-0 size-1/6"
      element :provider, "absolute right-0 bottom-0 max-h-1/3 max-w-1/3"
      element :holder, "font-semibold uppercase leading-none"
      element :mag_stripe, "absolute top-[3%] left-1/2 h-1/4 w-[calc(100%+2rem)] -translate-x-1/2 bg-foreground dark:bg-background"
      element :number, "font-mono leading-none @xs:text-2xl"
      element :expiry, "font-mono leading-none"
      element :cvv, "font-mono leading-none"
    end
  end
end
