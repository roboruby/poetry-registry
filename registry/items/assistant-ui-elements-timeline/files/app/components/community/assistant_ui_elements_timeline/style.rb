# frozen_string_literal: true

module Community
  module AssistantUiElementsTimeline
    # The original's card, row, dot, line and text classes.
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} flex w-full max-w-sm flex-col rounded-2xl p-4"

      element :event, "community-assistant-ui-elements-timeline-in grid grid-cols-[3.5rem_1rem_minmax(0,1fr)] gap-x-2"
      element :time, "text-muted-foreground pt-[3px] text-end tabular-nums"
      element :rail, "flex flex-col items-center"
      element :dot, "mt-1 size-2 shrink-0 rounded-full"
      element :dot_now, "bg-chart-2 ring-4 ring-chart-2/15 forced-colors:bg-[Highlight]"
      element :dot_past, "bg-muted-foreground forced-colors:bg-[CanvasText]"
      element :dot_future, "border-muted-foreground border bg-transparent"
      element :line, "w-px flex-1"
      element :line_done, "bg-foreground/15"
      element :line_future, "bg-foreground/[0.08]"
      element :body, "flex flex-col gap-0.5"
      element :body_gap, "pb-3"
      element :title, "text-[13px] break-words"
      element :title_done, "text-foreground/90"
      element :title_future, "text-muted-foreground"
      element :title_now, "font-medium"
      element :detail, "text-muted-foreground text-xs leading-relaxed break-words"
    end
  end
end
