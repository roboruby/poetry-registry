# frozen_string_literal: true

module Community
  module AssistantUiElementsOptionList
    # The original's classes over the shared surfaces. The open list's state
    # (selected, unavailable, locked) lives in data and aria attributes the
    # server renders and the controller updates, so the classes key on them;
    # red-600 becomes the theme's destructive token.
    class Style < Poetry::Core::Style
      S = Community::AssistantUiElementsSurfacesHelper
      ROW = "flex w-full items-start gap-2.5 rounded-xl px-2 py-2 text-start transition-colors outline-none " \
            "focus-visible:ring-1 focus-visible:ring-foreground/20"

      base "#{S::PAPER} flex w-full max-w-sm flex-col gap-1 rounded-2xl p-2"

      element :form, "contents"
      element :option, "group/option #{ROW} text-foreground/90 data-[unavailable=true]:text-muted-foreground " \
                       "aria-disabled:cursor-default data-[selected=true]:bg-foreground/[0.06] " \
                       "not-aria-disabled:not-data-[selected=true]:hover:bg-foreground/[0.035]"
      element :display_row, "#{ROW} data-[unavailable=true]:text-muted-foreground"
      element :receipt_row, "#{ROW} text-foreground/70"
      element :lead, "flex h-5 w-3.5 shrink-0 items-center justify-center"
      element :receipt_check, "text-muted-foreground size-3.5"
      element :checkbox, "flex size-3.5 items-center justify-center rounded-[5px] border border-foreground/15 transition-colors " \
                         "group-data-[selected=true]/option:border-foreground group-data-[selected=true]/option:bg-foreground"
      element :checkbox_check, "community-assistant-ui-elements-option-list-check hidden text-background size-2.5 " \
                               "group-data-[selected=true]/option:block"
      element :spinner, "text-muted-foreground size-3.5 animate-spin motion-reduce:animate-none"
      element :confirm_spinner, "size-3.5 animate-spin motion-reduce:animate-none"
      element :text, "flex min-w-0 flex-1 flex-col gap-0.5"
      element :label, "text-[13.5px] leading-5 break-words"
      element :description, "text-muted-foreground text-xs leading-4 break-words"
      element :error, "px-2 pb-1 text-xs break-words text-destructive"
      element :footer, "flex items-center justify-between gap-3 px-2 pt-1.5 pb-1"
      element :count, "#{S::MONO} text-muted-foreground tabular-nums"
      element :confirm, "#{S::INK_BUTTON} flex h-8 items-center gap-1.5 rounded-full px-3.5 text-xs font-medium " \
                        "aria-disabled:cursor-default aria-disabled:opacity-40 aria-disabled:hover:opacity-40"
      element :empty, "#{S::MONO} text-muted-foreground px-2 py-2"
    end
  end
end
