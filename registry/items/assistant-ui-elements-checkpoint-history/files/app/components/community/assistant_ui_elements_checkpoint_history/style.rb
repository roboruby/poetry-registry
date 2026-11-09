# frozen_string_literal: true

module Community
  module AssistantUiElementsCheckpointHistory
    # The original's list, row, dot and Restore classes.
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} flex w-full min-w-0 max-w-sm flex-col gap-1 rounded-2xl p-3"

      element :title, "px-1.5 pb-1 text-[13.5px] font-medium"
      element :row, "group flex items-center gap-2.5 rounded-xl px-1.5 py-1.5 transition-colors"
      element :row_current, "bg-foreground/[0.05]"
      element :row_idle, "hover:bg-foreground/[0.03]"
      element :row_ahead, "opacity-40"
      element :dot, "size-1.5 shrink-0 rounded-full"
      element :dot_current, "bg-chart-2"
      element :dot_ahead, "border-foreground/25 border"
      element :dot_past, "bg-foreground/25"
      element :text, "flex min-w-0 flex-1 flex-col"
      element :label, "truncate text-[13px]"
      element :restore, "text-muted-foreground hover:bg-foreground/[0.06] hover:text-foreground/90 flex h-6 shrink-0 items-center gap-1 " \
                        "rounded-full px-2 text-[11px] font-medium opacity-0 transition-[background-color,color,opacity,scale] duration-150 " \
                        "group-hover:opacity-100 focus-visible:opacity-100 active:scale-[0.96] motion-reduce:transition-none"
    end
  end
end
