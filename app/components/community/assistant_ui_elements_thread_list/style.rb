# frozen_string_literal: true

module Community
  module AssistantUiElementsThreadList
    # The original's classes. The active look is the surfaces FIELD classes
    # keyed on the row's data-active, so the controller flips one attribute.
    class Style < Poetry::Core::Style
      base "flex w-full max-w-[240px] flex-col gap-0.5"

      element :heading, "#{Community::AssistantUiElementsSurfacesHelper::MONO} text-muted-foreground px-3 pb-1.5"
      element :row, "group relative flex w-full items-center rounded-xl text-[13.5px] transition-colors " \
                    "data-[active=true]:bg-foreground/[0.04] dark:data-[active=true]:bg-foreground/[0.06] " \
                    "data-[active=true]:forced-colors:border"
      element :row_selectable, "data-[active=false]:hover:bg-foreground/[0.03]"
      element :content, "flex min-w-0 flex-1 items-center justify-between gap-2 rounded-xl px-3 py-2 text-start"
      element :pad_hover_two, "group-focus-within:pe-14 group-hover:pe-14"
      element :pad_hover_one, "group-focus-within:pe-9 group-hover:pe-9"
      element :title, "flex-1 truncate"
      element :meta, "#{Community::AssistantUiElementsSurfacesHelper::MONO} text-muted-foreground flex items-center gap-1.5 tabular-nums"
      element :meta_hide, "group-focus-within:hidden group-hover:hidden"
      element :dot, "size-1.5 rounded-full bg-chart-2 group-data-[active=true]:hidden"
      element :sr, "sr-only group-data-[active=true]:hidden"
      element :actions, "absolute end-2 flex items-center gap-0.5"
      element :actions_reveal, "opacity-0 group-focus-within:opacity-100 group-hover:opacity-100"
      element :form, "contents"
      element :action, "text-muted-foreground hover:bg-foreground/[0.06] hover:text-foreground/90 rounded-full p-1"
      element :icon, "size-3"
    end
  end
end
