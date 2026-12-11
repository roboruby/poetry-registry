# frozen_string_literal: true

module Community
  module CultUiWizardExpandable
    # Style dictionary for the step wizard: a centred column as wide as its
    # container up to 24rem (32rem from sm), the outline badge on the muted
    # surface, a box on the background rounded 0.5rem past the theme's
    # radius, a step rail that takes a hairline under it while a step is
    # open, step tabs that hold the muted wash and the foreground while
    # their step is active (the corners that meet it squared), and the
    # open step in a muted well under the rail with its footer buttons
    # sharing the row. The shadows, the edge fades, the spring and the
    # step's entrance and exit live in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "group/wizard mx-auto block w-full max-w-sm space-y-2 px-2 sm:max-w-lg sm:px-0"

      element :badge, "border-border bg-muted text-muted-foreground"
      element :shell, "w-full min-w-0 overflow-hidden rounded-[calc(var(--radius)+0.5rem)] bg-background " \
                      "text-foreground antialiased transition-shadow duration-200"
      element :rail, "relative z-10 group-data-open/wizard:border-b group-data-open/wizard:border-border/60"
      element :scroll, "w-full overflow-hidden"
      element :list, "flex w-max min-w-full touch-pan-x items-center p-px"
      element :tab, "group/tab flex min-h-11 shrink-0 items-center gap-2 whitespace-nowrap rounded-md px-3 py-3 " \
                    "text-muted-foreground text-sm outline-none transition-[color,background-color,scale] " \
                    "duration-150 ease-out focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-inset " \
                    "active:scale-[0.98] first:rounded-l-none last:rounded-r-none " \
                    "not-data-active:hover:bg-muted/60 not-data-active:active:bg-muted/70 " \
                    "data-active:rounded-b-none data-active:bg-muted/50 data-active:font-medium " \
                    "data-active:text-foreground sm:min-h-0 sm:px-4 sm:py-4"
      element :number, "flex size-5 shrink-0 items-center justify-center rounded-full bg-muted/50 font-bold " \
                       "text-[10px] text-muted-foreground tabular-nums leading-none transition-colors duration-200 " \
                       "ease-out group-data-active/tab:bg-primary/15 group-data-active/tab:text-primary"
      element :label, "font-medium text-foreground text-xs sm:text-sm"
      element :fade, "pointer-events-none absolute inset-0 z-10"
      element :panel, "overflow-hidden"
      element :inner, "px-2 pb-2"
      element :well, "rounded-b-(--radius) bg-muted/50 px-3 pt-4 pb-1"
      element :step, "space-y-4 pb-2"
      element :intro, "space-y-2"
      element :title, "text-balance font-medium text-foreground text-lg"
      element :description, "text-pretty text-muted-foreground text-sm"
      element :content, "min-w-0"
      element :nav, "pt-1"
      element :buttons, "flex min-w-0 gap-2 sm:gap-3"
      element :button, "min-h-11 flex-1 sm:min-h-10"
    end
  end
end
