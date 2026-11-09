# frozen_string_literal: true

module Community
  module AssistantUiElementsDraftRestore
    # The original's card, text and button classes.
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} community-assistant-ui-elements-draft-restore-enter " \
           "flex w-full max-w-sm items-center gap-2.5 rounded-2xl py-2 pr-2 pl-3.5"

      element :icon, "text-muted-foreground size-3.5 shrink-0"
      element :column, "flex min-w-0 flex-1 flex-col"
      element :text, "text-foreground/70 truncate text-[13px]"
      element :meta, "text-muted-foreground"
      element :form, "shrink-0"
      element :restore, "text-foreground/70 hover:bg-foreground/[0.06] hover:text-foreground/95 shrink-0 rounded-full px-2.5 py-1 " \
                        "text-xs font-medium transition-[background-color,color,scale] duration-150 active:scale-[0.96] " \
                        "disabled:pointer-events-none disabled:opacity-50"
      element :discard, "#{Community::AssistantUiElementsSurfacesHelper::GHOST_BUTTON} size-7 shrink-0 disabled:pointer-events-none disabled:opacity-50"
      element :x, "size-3.5 shrink-0"
    end
  end
end
