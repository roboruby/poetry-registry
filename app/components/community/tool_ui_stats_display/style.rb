# frozen_string_literal: true

module Community
  module ToolUiStatsDisplay
    # Style dictionary for the stats display.
    class Style < Poetry::Core::Style
      base "w-full min-w-0"

      element :card, "overflow-clip rounded-lg border bg-card pt-2 text-card-foreground shadow-sm"
      element :header, "border-b border-border px-6 pt-3 pb-4"
      element :title, "text-pretty font-semibold leading-none"
      element :description, "mt-1.5 text-pretty text-sm text-muted-foreground"
      element :content, "@container overflow-hidden"
      element :grid, "grid @[440px]:-mt-px @[440px]:-ml-px"
      element :cell, "overflow-clip border-border py-3 first:pt-0 @[440px]:border-t @[440px]:border-l @[440px]:first:pt-3"
      element :stat, "relative flex min-h-28 flex-col gap-1 px-6"
      # As in the original, h-full beside top-2 wins over bottom-2: the line
      # spans the stat's height, set 8px down.
      element :spark, "pointer-events-none absolute inset-x-0 top-2 bottom-2 h-full w-full shrink-0"
      element :label, "relative text-xs font-normal uppercase tracking-wider text-muted-foreground opacity-90"
      element :row, "relative flex items-baseline gap-2 pb-2"
      element :value, "font-light tracking-normal tabular-nums"
      element :suffix, "ml-0.5 text-[0.65em] opacity-80"
      element :delta, "inline-flex items-center gap-1 rounded-full px-1.5 py-0.5 text-xs tabular-nums"
      element :delta_label, "font-normal text-muted-foreground"
    end
  end
end
