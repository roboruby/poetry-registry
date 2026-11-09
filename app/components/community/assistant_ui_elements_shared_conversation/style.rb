# frozen_string_literal: true

module Community
  module AssistantUiElementsSharedConversation
    # The original's card, rows and bubble classes.
    class Style < Poetry::Core::Style
      base "bg-background border border-border/60 dark:bg-popover flex w-full max-w-sm flex-col overflow-hidden rounded-2xl"

      element :header, "flex items-center gap-2.5 px-4 pt-3.5 pb-3"
      element :link, "text-muted-foreground size-3.5 shrink-0"
      element :heading, "flex min-w-0 flex-1 flex-col"
      element :title, "truncate text-[13.5px] font-medium"
      element :meta, "text-muted-foreground truncate"
      element :muted, "text-muted-foreground"
      element :turns, "border-foreground/[0.07] flex flex-col gap-2.5 border-t px-4 py-3.5"
      element :footer, "border-foreground/[0.07] flex items-center gap-2 border-t px-4 py-3"
      element :form, "ms-auto flex"
      element :button, "flex h-8 items-center rounded-full px-3.5 text-xs font-medium"

      element :turn, "text-[13px] leading-relaxed text-foreground/70 " \
                     "data-[role=user]:bg-foreground/[0.05] data-[role=user]:ms-auto data-[role=user]:max-w-[85%] " \
                     "data-[role=user]:rounded-2xl data-[role=user]:px-3 data-[role=user]:py-2 data-[role=user]:text-inherit"
    end
  end
end
