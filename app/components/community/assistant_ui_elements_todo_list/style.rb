# frozen_string_literal: true

module Community
  module AssistantUiElementsTodoList
    # The original's classes.
    class Style < Poetry::Core::Style
      base "flex w-full max-w-sm flex-col gap-3"

      element :header, "flex items-start justify-between gap-3"
      element :heading, "min-w-0"
      element :title, "text-[13.5px] font-medium"
      element :description, "text-muted-foreground text-xs leading-4 break-words"
      element :count, "text-muted-foreground shrink-0 whitespace-nowrap tabular-nums"
      element :list, "flex flex-col gap-1"
      element :item, "community-assistant-ui-elements-todo-list-in flex items-start gap-2.5 py-0.5 text-[13.5px]"
      element :marker, "flex size-4 h-5 shrink-0 items-center justify-center"
      element :box_done, "border-foreground/20 bg-foreground/[0.06] flex size-3.5 items-center justify-center rounded-[5px] border"
      element :box_failed, "flex size-3.5 items-center justify-center rounded-[5px] border border-destructive/25 bg-destructive/[0.08]"
      element :box_cancelled, "border-foreground/15 text-muted-foreground flex size-3.5 items-center justify-center rounded-[5px] border"
      element :box_pending, "border-foreground/15 size-3.5 rounded-[5px] border"
      element :icon_done, "text-muted-foreground size-2.5 shrink-0"
      element :icon_failed, "size-2.5 shrink-0 text-destructive"
      element :icon_cancelled, "size-2.5 shrink-0"
      element :icon_active, "size-3.5 shrink-0 animate-spin text-chart-2 motion-reduce:animate-none"
      element :body, "min-w-0 flex-1 leading-5 break-words"
      element :text_muted_struck, "text-muted-foreground line-through decoration-[1.5px]"
      element :text_active, "text-foreground/90"
      element :text_muted, "text-muted-foreground"
      element :text_failed, "text-destructive"
      element :detail, "text-muted-foreground text-xs leading-4 break-words"
      element :toggle, "self-start px-2 py-1 text-xs font-medium"
    end
  end
end
