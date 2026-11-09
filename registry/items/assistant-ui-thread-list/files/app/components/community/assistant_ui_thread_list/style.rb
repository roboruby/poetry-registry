# frozen_string_literal: true

module Community
  module AssistantUiThreadList
    # Style dictionary for the thread list: a tight column of 32px rows,
    # muted group labels, rows that tint on hover, focus, when current and
    # while their menu is open, and a More button that shows itself on the
    # same states and makes room for itself in the title.
    class Style < Poetry::Core::Style
      base "flex flex-col gap-0.5"

      element :new, "justify-start gap-2 rounded-md px-2.5 font-normal hover:bg-muted data-active:bg-muted"
      element :new_icon, "size-4 shrink-0"
      element :new_label, "whitespace-nowrap"
      element :search, "relative px-0.5 py-1"
      element :search_icon, "pointer-events-none absolute start-3 top-1/2 size-4 -translate-y-1/2 text-muted-foreground"
      element :search_input, "h-8 ps-8"
      element :items, "flex flex-col gap-0.5"
      element :group, "flex flex-col gap-0.5"
      element :group_label, "px-2.5 pt-3 pb-1 text-xs font-medium text-muted-foreground"
      element :empty, "px-2.5 py-4 text-sm text-muted-foreground"
      element :skeleton_list, "flex flex-col gap-0.5"
      element :skeleton_row, "flex h-8 items-center px-2.5"
      element :skeleton, "h-3.5 w-full"
      element :item, "group relative flex h-8 items-center rounded-md transition-colors hover:bg-muted focus-visible:bg-muted " \
                     "focus-visible:outline-none data-active:bg-muted has-focus-visible:bg-muted has-[[data-popup-open]]:bg-muted " \
                     "motion-reduce:transition-none"
      element :trigger, "flex h-full min-w-0 flex-1 items-center rounded-md px-2.5 text-start text-sm outline-none " \
                        "focus-visible:ring-1 focus-visible:ring-ring/50 group-hover:pe-9 group-has-focus-visible:pe-9 " \
                        "group-has-[[data-popup-open]]:pe-9 group-data-active:pe-9"
      element :running, "me-1.5 size-3.5 shrink-0 animate-spin text-muted-foreground motion-reduce:animate-none"
      element :title, "min-w-0 flex-1 truncate"
      element :rename_form, "flex h-full min-w-0 flex-1 items-center"
      element :rename_input, "h-7 min-w-0 flex-1 ps-2.5 pe-9"
      element :more, "absolute end-1.5 top-1/2 -translate-y-1/2 opacity-0 group-hover:opacity-100 group-has-focus-visible:opacity-100 " \
                     "group-data-active:opacity-100 data-popup-open:bg-accent data-popup-open:opacity-100"
      element :more_icon, "size-3.5"
      element :menu, "min-w-32 rounded-xl p-1.5"
      element :menu_item, "gap-2"
      element :menu_icon, "size-4"
    end
  end
end
