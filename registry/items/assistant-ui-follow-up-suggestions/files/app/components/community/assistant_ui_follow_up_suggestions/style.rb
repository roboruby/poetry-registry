# frozen_string_literal: true

module Community
  module AssistantUiFollowUpSuggestions
    # Style dictionary for the follow-up row: a full-width sideways
    # scroller (its scrollbar hidden and its fade mask in the item's
    # stylesheet) whose py-1/-my-1 gives focus rings room without changing
    # the outer height, a centred row that keeps its own width, and quiet
    # bordered chips.
    class Style < Poetry::Core::Style
      base "-my-1 w-full overflow-x-auto py-1"

      element :row, "mx-auto flex min-h-8 w-max items-center gap-2 px-0.5"
      element :chip, "rounded-md border border-foreground/10 px-2.5 py-1 text-sm whitespace-nowrap outline-none transition-colors ease-in " \
                     "hover:border-foreground/25 hover:bg-foreground/[0.03] focus-visible:border-ring focus-visible:ring-[3px] " \
                     "focus-visible:ring-ring/50 motion-reduce:transition-none"
      element :label, "ms-1 text-muted-foreground"
    end
  end
end
