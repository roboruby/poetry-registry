# frozen_string_literal: true

module Community
  module ToolUiParameterSlider
    # Style dictionary for the parameter slider: a bordered card of 48px
    # tracks with a masked fill, ticks, a two-bar handle and the label and
    # value over them, and pill buttons under the card. The hover, drag,
    # split and edge states live in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "@container/parameter-slider isolate flex w-full min-w-0 max-w-md flex-col gap-3 text-foreground"

      element :card, "flex w-full flex-col overflow-hidden rounded-2xl border bg-card px-5 py-3 shadow-xs"
      element :row_wrap, "py-2"
      element :row, "relative isolate flex h-12 w-full touch-none items-center select-none"
      element :disabled, "pointer-events-none opacity-50"
      element :track, "absolute inset-0 overflow-hidden rounded-sm ring-1 ring-border ring-inset"
      element :track_surface, "bg-muted"
      element :fill, "absolute inset-0"
      element :fill_surface, "bg-primary/30 dark:bg-primary/40"
      element :tick, "pointer-events-none absolute bottom-px w-px -translate-x-1/2"
      element :subtick, "h-1.5 bg-foreground/8"
      element :major_tick, "h-2 bg-foreground/15"
      element :center_tick, "h-2 bg-foreground/30"
      element :edge_tick, "h-2 bg-transparent"
      element :reflection, "pointer-events-none absolute inset-0 rounded-sm"
      element :handle, "pointer-events-none absolute top-1/2 z-0 block w-3 -translate-x-1/2 -translate-y-1/2 rounded-sm"
      element :bar, "absolute left-1/2 -translate-x-1/2"
      element :bar_top, "top-0"
      element :bar_bottom, "bottom-0"
      element :bar_surface, "bg-primary"
      element :text, "pointer-events-none absolute inset-x-3 top-1/2 z-10 flex -translate-y-[calc(50%+0.5px)] items-center justify-between"
      element :label, "-mt-px rounded-full px-2 py-px text-sm font-normal tracking-wide text-primary"
      element :value, "-mt-px -mb-0.5 flex h-6 items-center rounded-full px-2 font-mono text-xs tabular-nums text-foreground"
      element :control, "absolute inset-0 z-20 h-12 cursor-grab active:cursor-grabbing"
      element :actions, "@container/actions"
      element :buttons, "flex flex-col gap-3 @sm/actions:flex-row @sm/actions:flex-wrap @sm/actions:items-center @sm/actions:gap-2"
      element :align_left, "@sm/actions:justify-start"
      element :align_center, "@sm/actions:justify-center"
      element :align_right, "@sm/actions:justify-end"
      element :button, "min-h-11 w-full justify-center rounded-full px-4! text-base @sm/actions:min-h-0 @sm/actions:w-auto @sm/actions:px-3 @sm/actions:py-2 @sm/actions:text-sm " \
                       "data-confirming:ring-2 data-confirming:ring-destructive data-confirming:ring-offset-2 data-confirming:ring-offset-background " \
                       "motion-safe:data-confirming:animate-pulse"
      # The original's spinner, its icon and its shortcut key: the spinner
      # takes the icon's place and hides the key while the action runs.
      element :spinner, "hidden size-4 motion-safe:animate-spin group-data-loading/button:block"
      element :button_icon, "size-4 group-data-loading/button:hidden"
      # Its own text colour, so it reads on a filled button.
      element :kbd, "ml-2.5 hidden rounded-lg border border-border bg-muted px-2 py-0.5 font-mono text-xs font-medium text-foreground sm:inline-block " \
                    "group-data-loading/button:hidden"
    end
  end
end
