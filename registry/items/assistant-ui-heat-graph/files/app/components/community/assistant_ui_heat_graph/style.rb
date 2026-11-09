# frozen_string_literal: true

module Community
  module AssistantUiHeatGraph
    # Style dictionary for the heat graph. The original's blue-500 tints at
    # 25, 45, 70 and 100 percent are the theme's chart-2 at the same
    # opacities, so the graph follows the host's theme.
    class Style < Poetry::Core::Style
      base "relative flex w-full min-w-0 flex-col gap-2"

      element :scroller, "flex flex-row-reverse overflow-x-auto"
      element :body, "flex min-w-fit grow flex-col gap-2"
      element :months, "ms-10 grid h-5 gap-x-[3px] overflow-hidden"
      element :month, "w-0 text-xs whitespace-nowrap text-muted-foreground"
      element :rows, "flex gap-2"
      element :days, "flex w-8 shrink-0 flex-col justify-between py-[2px]"
      element :day, "flex h-[13px] items-center text-xs text-muted-foreground"
      element :grid, "grid flex-1 grid-flow-col gap-[3px]"
      element :cell_0, "aspect-square w-full min-w-[9px] rounded-sm bg-foreground/[0.06] inset-ring inset-ring-border outline-offset-1 focus-visible:outline-2 focus-visible:outline-ring forced-colors:border"
      element :cell_1, "aspect-square w-full min-w-[9px] rounded-sm bg-chart-2/25 outline-offset-1 focus-visible:outline-2 focus-visible:outline-ring forced-color-adjust-none"
      element :cell_2, "aspect-square w-full min-w-[9px] rounded-sm bg-chart-2/45 outline-offset-1 focus-visible:outline-2 focus-visible:outline-ring forced-color-adjust-none"
      element :cell_3, "aspect-square w-full min-w-[9px] rounded-sm bg-chart-2/70 outline-offset-1 focus-visible:outline-2 focus-visible:outline-ring forced-color-adjust-none"
      element :cell_4, "aspect-square w-full min-w-[9px] rounded-sm bg-chart-2 outline-offset-1 focus-visible:outline-2 focus-visible:outline-ring forced-color-adjust-none"
      element :legend, "ms-auto flex items-center gap-1 text-xs text-muted-foreground"
      element :legend_0, "h-[13px] w-[13px] rounded-sm bg-foreground/[0.06] inset-ring inset-ring-border forced-colors:border"
      element :legend_1, "h-[13px] w-[13px] rounded-sm bg-chart-2/25 forced-color-adjust-none"
      element :legend_2, "h-[13px] w-[13px] rounded-sm bg-chart-2/45 forced-color-adjust-none"
      element :legend_3, "h-[13px] w-[13px] rounded-sm bg-chart-2/70 forced-color-adjust-none"
      element :legend_4, "h-[13px] w-[13px] rounded-sm bg-chart-2 forced-color-adjust-none"
      element :tooltip, "pointer-events-none absolute top-0 left-0 z-50 rounded-md bg-foreground px-3 py-1.5 text-xs whitespace-nowrap text-background"
    end
  end
end
