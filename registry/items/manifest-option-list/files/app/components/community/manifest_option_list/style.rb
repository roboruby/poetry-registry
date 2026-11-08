# frozen_string_literal: true

module Community
  module ManifestOptionList
    # Style dictionary for the option list: a card of rounded pills, a
    # chosen pill filled with the foreground colour, and a right-aligned
    # Confirm below.
    class Style < Poetry::Core::Style
      base "flex w-full min-w-0 flex-col gap-3 rounded-lg bg-card p-4"

      element :pills, "flex flex-wrap gap-2"
      element :pill, "group inline-flex cursor-pointer items-center gap-1.5 rounded-full border border-border bg-background px-2.5 py-1 text-xs transition-colors hover:bg-muted " \
                     "data-[selected=true]:border-foreground data-[selected=true]:bg-foreground data-[selected=true]:text-background " \
                     "disabled:cursor-not-allowed disabled:opacity-50 disabled:hover:bg-background sm:gap-2 sm:px-3 sm:py-1.5 sm:text-sm"
      element :description, "text-[10px] text-muted-foreground group-data-[selected=true]:text-background/70 sm:text-xs"
      element :tick, "hidden size-3 group-data-[selected=true]:block sm:size-3.5"
      element :actions, "flex justify-end"
    end
  end
end
