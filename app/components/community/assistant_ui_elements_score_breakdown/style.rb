# frozen_string_literal: true

module Community
  module AssistantUiElementsScoreBreakdown
    # The original's classes; the verdict tones are the theme's success,
    # warning and destructive tokens.
    class Style < Poetry::Core::Style
      TONES = {
        "good" => "bg-success/12 text-success",
        "fair" => "bg-warning/12 text-warning",
        "poor" => "bg-destructive/12 text-[oklch(from_var(--destructive)_calc(l*0.85)_c_h)] dark:text-destructive"
      }.freeze

      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} flex w-full max-w-sm flex-col gap-3 rounded-2xl p-4"

      element :header, "flex items-baseline gap-2"
      element :total, "text-2xl font-medium tracking-tight tabular-nums"
      element :out_of, "text-muted-foreground tabular-nums"
      element :verdict, "ms-auto rounded-full px-2 py-0.5 text-xs font-medium"
      element :list, "flex flex-col gap-2"
      element :row, "community-assistant-ui-elements-score-breakdown-row flex flex-col gap-1"
      element :line, "flex items-baseline gap-2"
      element :label, "text-foreground/75 min-w-0 flex-1 truncate text-[13px]"
      element :weight, "text-muted-foreground shrink-0"
      element :score, "text-muted-foreground shrink-0 tabular-nums"
      element :meter, "bg-foreground/[0.06] inset-ring-border h-[3px] w-full overflow-hidden rounded-full inset-ring forced-colors:outline"
      element :fill, "bg-chart-2 block h-full rounded-full transition-[width] duration-500 forced-color-adjust-none motion-reduce:transition-none"
      element :note, "text-muted-foreground text-xs leading-relaxed break-words"
    end
  end
end
