# frozen_string_literal: true

module Community
  module AssistantUiElementsBackgroundInbox
    # The original's inbox paper, row and text classes.
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} flex w-full max-w-sm min-w-0 flex-col gap-1 rounded-2xl p-3"

      element :header, "flex items-baseline justify-between px-1 pb-1"
      element :heading, "text-[13.5px] font-medium"
      element :row, "flex w-full min-w-0 items-center gap-2.5 rounded-xl px-1.5 py-2 text-start transition-colors"
      element :icon_box, "flex size-3.5 shrink-0 items-center justify-center"
      element :body, "flex min-w-0 flex-1 flex-col gap-0.5"
      element :title, "truncate text-[13px]"
      element :summary, "text-muted-foreground truncate"
      element :elapsed, "text-muted-foreground shrink-0 tabular-nums"
    end
  end
end
