# frozen_string_literal: true

module Community
  module AssistantUiElementsTraceWaterfall
    # PAPER is the surfaces helper's string, inlined here as a class passed to root_attributes is dropped.
    # The original's card, row, track and bar classes.
    class Style < Poetry::Core::Style
      base "bg-background border border-border/60 dark:bg-popover flex w-full max-w-md flex-col gap-2 rounded-2xl p-4"

      element :header, "flex items-baseline justify-between"
      element :title, "text-[13.5px] font-medium"
      element :total, "text-muted-foreground tabular-nums"
      element :list, "flex flex-col gap-1"
      element :row, "community-assistant-ui-elements-trace-waterfall-in grid grid-cols-[7.5rem_1fr_2.5rem] items-center gap-2"
      element :name, "text-foreground/70 min-w-0 truncate text-xs"
      element :track, "relative flex h-4 min-w-0 items-center"
      element :bar, "absolute h-[7px] rounded-full transition-[width] duration-500 ease-out motion-reduce:transition-none"
      element :running, "bg-chart-2 animate-pulse motion-reduce:animate-none"
      element :completed, "bg-foreground/35"
      element :failed, "bg-destructive/80"
      element :duration, "text-muted-foreground text-end tabular-nums"
    end
  end
end
