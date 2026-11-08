# frozen_string_literal: true

module Community
  module AssistantUiElementsModelSelector
    # Style dictionary: the trigger's cva (three looks, three sizes), the
    # 18rem panel with no padding of its own, the list rows with a check
    # at the end, and the Thinking row of effort pills.
    class Style < Poetry::Core::Style
      base "inline-flex"

      element :form, "contents"

      element :trigger, "focus-visible:ring-ring/50 flex w-fit items-center justify-between gap-2 overflow-hidden " \
                        "rounded-md text-sm whitespace-nowrap transition-colors outline-none focus-visible:ring-1 " \
                        "disabled:cursor-not-allowed disabled:opacity-50 [&_svg]:pointer-events-none [&_svg]:shrink-0 " \
                        "[&_svg:not([class*='size-'])]:size-3.5"
      element :trigger_outline, "border-input hover:bg-accent hover:text-accent-foreground border bg-transparent"
      element :trigger_ghost, "hover:bg-accent hover:text-accent-foreground"
      element :trigger_muted, "bg-secondary text-secondary-foreground hover:bg-secondary/80"
      element :trigger_size_default, "h-9 px-3 py-2"
      element :trigger_size_sm, "h-8 px-2.5 py-1.5 text-xs"
      element :trigger_size_lg, "h-10 px-4 py-2.5"

      element :value, "flex min-w-0 items-center gap-2"
      element :placeholder, "text-muted-foreground"
      element :value_name, "truncate font-medium"
      element :value_effort, "text-muted-foreground min-w-7.5 truncate text-center"
      element :icon, "flex size-3.5 shrink-0 items-center justify-center [&_svg]:size-3.5"
      element :chevron, "size-4 opacity-50"

      element :content, "bg-popover block w-72 min-w-(--anchor-width) gap-0 overflow-hidden rounded-xl p-0"
      element :command, "bg-transparent rounded-none [&_[data-slot=command-list]]:[scrollbar-width:none] " \
                        "[&_[data-slot=command-list]::-webkit-scrollbar]:hidden"
      element :command_unfiltered, "[&_[data-slot=command-input-wrapper]]:sr-only"

      element :item, "relative items-start gap-2 rounded-lg py-2 ps-3 pe-9 " \
                     "[&>[data-slot=command-item-text]]:items-start [&_svg:not([class*='size-'])]:size-3.5"
      element :item_icon, "mt-[3px] flex size-3.5 shrink-0 items-center justify-center [&_svg]:size-3.5"
      element :item_body, "flex min-w-0 flex-col"
      element :item_name, "truncate font-medium"
      element :item_description, "text-muted-foreground truncate text-xs"
      element :check, "absolute end-3 top-2.5 flex size-4 items-center justify-center"

      element :effort, "flex cursor-default items-center justify-between gap-3 border-t px-3 py-2"
      element :effort_label, "text-muted-foreground text-xs"
      element :effort_group, "flex items-center gap-0.5"
      element :radio, "focus-visible:ring-ring/50 text-muted-foreground hover:bg-muted hover:text-foreground rounded-md " \
                      "px-2 py-1 text-xs transition-colors outline-none focus-visible:ring-1 " \
                      "data-[state=checked]:bg-accent data-[state=checked]:text-accent-foreground " \
                      "data-[state=checked]:font-medium"
    end
  end
end
