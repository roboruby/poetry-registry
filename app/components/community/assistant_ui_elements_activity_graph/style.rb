# frozen_string_literal: true

module Community
  module AssistantUiElementsActivityGraph
    # Style dictionary for the activity graph. The card is the shared
    # elements PAPER surface; labels use the shared MONO. The original's
    # blue-500 (dark: blue-400) tints at 25, 45, 70 and 100 percent are the
    # theme's chart-2 at the same opacities, so the graph follows the
    # host's theme.
    class Style < Poetry::Core::Style
      MONO = Community::AssistantUiElementsSurfacesHelper::MONO
      CELL = "size-[9px] rounded-[2px]"
      TINTS = [
        "bg-foreground/[0.06] inset-ring inset-ring-border forced-colors:border",
        "bg-chart-2/25 forced-color-adjust-none",
        "bg-chart-2/45 forced-color-adjust-none",
        "bg-chart-2/70 forced-color-adjust-none",
        "bg-chart-2 forced-color-adjust-none"
      ].freeze

      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} flex w-full max-w-sm flex-col gap-3 rounded-2xl p-4"

      element :header, "flex items-baseline justify-between"
      element :title, "text-[13.5px] font-medium"
      element :total, "#{MONO} text-muted-foreground tabular-nums"
      element :body, "flex flex-col gap-2"
      element :rows, "flex gap-2"
      element :days, "flex shrink-0 flex-col gap-[3px]"
      element :day, "#{MONO} flex h-[9px] items-center leading-none text-muted-foreground"
      element :scroller, "flex min-w-0 flex-row-reverse overflow-x-auto"
      element :grid, "grid shrink-0 grid-flow-col gap-[3px]"
      element :legend, "flex items-center gap-1.5 self-end"
      element :legend_label, "#{MONO} text-muted-foreground"
      TINTS.each_with_index do |tint, level|
        element :"cell_#{level}", "#{CELL} #{tint}"
        element :"swatch_#{level}", "#{CELL} #{tint}"
      end
    end
  end
end
