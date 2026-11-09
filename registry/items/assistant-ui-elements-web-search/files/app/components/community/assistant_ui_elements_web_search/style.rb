# frozen_string_literal: true

module Community
  module AssistantUiElementsWebSearch
    # The original's chip, status and row classes.
    class Style < Poetry::Core::Style
      base "flex w-full max-w-sm flex-col gap-2.5"

      element :query, "text-foreground/70 inline-flex w-fit items-center gap-1.5 rounded-full px-3.5 py-2 text-xs"
      element :search_icon, "text-muted-foreground size-3 shrink-0"
      element :status, "text-muted-foreground text-xs"
      element :fade, "community-assistant-ui-elements-web-search-fade"
      element :results, "flex min-h-[5.75rem] flex-col"
      element :result, "community-assistant-ui-elements-web-search-in hover:bg-foreground/[0.03] -mx-2.5 flex items-center gap-2.5 rounded-xl px-2.5 py-1.5 transition-colors duration-300"
      element :initial, "bg-foreground/[0.06] text-muted-foreground flex size-4 shrink-0 items-center justify-center rounded text-[9px] font-medium"
      element :title, "text-foreground/90 min-w-0 flex-1 truncate text-[13.5px]"
      element :domain, "text-muted-foreground shrink-0"
    end
  end
end
