# frozen_string_literal: true

module Community
  module AssistantUiElementsReasoningEffort
    # The original's classes.
    class Style < Poetry::Core::Style
      base "flex w-full max-w-sm flex-col gap-2.5"

      element :header, "flex items-baseline justify-between"
      element :title, "text-[13.5px] font-medium"
      element :total, "text-muted-foreground tabular-nums"
      element :levels, "flex gap-0.5 rounded-full p-0.5"
      element :level, "flex-1 rounded-full py-1 text-xs font-medium transition-[background-color,color,scale] duration-150"
      element :selectable, "aria-pressed:bg-background aria-pressed:text-foreground/90 aria-[pressed=false]:text-muted-foreground aria-[pressed=false]:hover:text-foreground/70"
      element :meter, "bg-foreground/[0.06] inset-ring-border h-[3px] w-full overflow-hidden rounded-full inset-ring forced-colors:outline"
      element :fill, "block h-full rounded-full bg-chart-2 transition-[width] duration-500 forced-color-adjust-none motion-reduce:transition-none"
    end
  end
end
