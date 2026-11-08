# frozen_string_literal: true

module Community
  module AssistantUiComposerTriggerPopover
    # Style dictionary for the trigger popover: a popover-coloured panel
    # above its textarea (absolute, bottom-full, w-64, rounded-xl, bordered,
    # its own background), accent-highlighted rows, a quiet uppercase back
    # button and muted empty lines.
    class Style < Poetry::Core::Style
      base "absolute start-0 bottom-full z-50 mb-2 w-64 overflow-hidden rounded-xl border bg-popover text-popover-foreground"

      element :categories, "flex flex-col py-1"
      element :category, "flex cursor-default items-center justify-between gap-2 px-3 py-2 text-sm transition-colors outline-none " \
                         "hover:bg-accent data-[highlighted]:bg-accent motion-reduce:transition-none"
      element :category_label, "flex items-center gap-2"
      element :muted_icon, "size-4 text-muted-foreground"
      element :items, "flex flex-col"
      element :back, "flex w-full items-center gap-1.5 border-b px-3 py-2 text-xs tracking-wide text-muted-foreground uppercase " \
                     "transition-colors hover:bg-accent motion-reduce:transition-none"
      element :back_icon, "size-3.5"
      element :list, "py-1"
      element :item, "flex w-full cursor-default flex-col items-start gap-0.5 px-3 py-2 text-start transition-colors outline-none " \
                     "hover:bg-accent data-[highlighted]:bg-accent motion-reduce:transition-none"
      element :item_label, "flex items-center gap-2 text-sm font-medium"
      element :item_icon, "size-3.5 text-primary"
      element :description, "ms-5.5 text-xs leading-tight text-muted-foreground"
      element :empty, "px-3 py-2 text-sm text-muted-foreground"
    end
  end
end
