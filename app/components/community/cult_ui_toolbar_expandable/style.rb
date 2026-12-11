# frozen_string_literal: true

module Community
  module CultUiToolbarExpandable
    # Style dictionary for the step toolbar: a centred column as wide as its
    # container up to 24rem (32rem from sm), the outline badge on the muted
    # surface, a rounded box on the background whose panel clips while its
    # height springs, the step card on half the muted surface, and step
    # buttons that hold the muted wash, the foreground and a tinted number
    # while their step is active. The shadows, the edge fades and the
    # spring live in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "mx-auto block w-full max-w-sm space-y-2 px-2 sm:max-w-lg sm:px-0"

      element :badge, "border-border bg-muted text-muted-foreground"
      element :box, "w-full overflow-hidden rounded-2xl bg-background text-foreground"
      element :panel, "overflow-hidden"
      element :inner, "px-2 pt-2 pb-1"
      element :content, "min-w-0"
      element :heading, "px-2 font-medium text-foreground text-sm"
      element :card, "mt-3 rounded-[0.8rem] bg-muted/50 px-3 py-4"
      element :body, "space-y-4 pb-3"
      element :intro, "space-y-2"
      element :title, "font-medium text-foreground text-lg"
      element :description, "text-muted-foreground text-sm"
      element :step, "min-w-0"
      element :bar, "relative z-10"
      element :scroll, "w-full overflow-hidden"
      element :row, "flex w-max min-w-full items-center p-px"
      element :trigger, "group/step flex min-h-11 shrink-0 items-center gap-2 whitespace-nowrap px-3 py-3 " \
                        "text-muted-foreground text-sm outline-none transition-colors " \
                        "focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-inset " \
                        "not-data-active:hover:bg-muted/60 not-data-active:active:bg-muted/70 " \
                        "data-active:bg-muted/50 data-active:font-medium data-active:text-foreground " \
                        "sm:min-h-0 sm:px-4 sm:py-4"
      element :number, "flex size-5 items-center justify-center rounded-md font-bold text-[10px] " \
                       "transition-all duration-300"
      element :digit, "w-full rounded-md bg-muted/50 text-muted-foreground " \
                      "group-data-active/step:bg-info/10 group-data-active/step:text-info " \
                      "dark:group-data-active/step:bg-info/20"
      element :label, "font-medium text-foreground text-xs sm:text-sm"
      element :fade, "pointer-events-none absolute inset-0 z-10"
    end
  end
end
