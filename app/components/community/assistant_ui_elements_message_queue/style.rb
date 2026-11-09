# frozen_string_literal: true

module Community
  module AssistantUiElementsMessageQueue
    # The original's queue, card, dot and row classes.
    class Style < Poetry::Core::Style
      base "flex w-full max-w-sm flex-col gap-2"

      element :running, "flex items-center gap-2.5 rounded-2xl p-3"
      element :live, "relative flex size-2 shrink-0"
      element :ping, "absolute inline-flex size-full animate-ping rounded-full bg-chart-2/60 motion-reduce:hidden"
      element :dot, "relative inline-flex size-2 rounded-full bg-chart-2"
      element :running_text, "text-foreground/90 min-w-0 flex-1 truncate text-[13.5px]"
      element :running_label, "text-muted-foreground shrink-0"
      element :summary, "flex items-baseline justify-between px-1"
      element :muted, "text-muted-foreground"
      element :list, "flex flex-col gap-1.5"
      element :item, "community-assistant-ui-elements-message-queue-item flex items-center gap-2.5 rounded-2xl py-2 pr-2 pl-3"
      element :number, "text-muted-foreground w-3 shrink-0 tabular-nums"
      element :text, "text-foreground/60 min-w-0 flex-1 truncate text-[13.5px]"
      element :arrow, "text-foreground/25 size-3 shrink-0"
      element :cancel_form, "contents"
      element :cancel, "size-6 shrink-0"
      element :x, "size-3.5"
    end
  end
end
