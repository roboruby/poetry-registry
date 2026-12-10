# frozen_string_literal: true

module Community
  module CultUiExpandable
    # The expandable card's classes: a box with a pointer cursor, a frame
    # centred in it a margin narrower (wider margins on wider screens), a
    # shadowed band round a ringed surface in the card colour (muted in
    # dark), and the padded header, content and footer the block lays out.
    # The root never grows wider than the space it is given.
    # The box's sizes, the regions and every motion live in the item's
    # stylesheet, keyed on data-state.
    class Style < Poetry::Core::Style
      base "group/cult-ui-expandable max-w-full"

      element :card, "relative cursor-pointer"
      element :frame, "relative mx-auto grid w-full max-w-[calc(100%-1rem)] grid-cols-1 rounded-lg " \
                      "sm:max-w-[calc(100%-2rem)] sm:rounded-xl md:max-w-[calc(100%-4rem)] md:rounded-[2rem]"
      element :toggle, "absolute inset-0 cursor-pointer rounded-lg outline-none " \
                       "focus-visible:ring-[3px] focus-visible:ring-ring/50 sm:rounded-xl md:rounded-[2rem]"
      element :band, "relative grid grid-cols-1 rounded-lg p-1 shadow-md sm:rounded-xl sm:p-1.5 md:rounded-[2rem] md:p-2"
      element :surface, "rounded-md bg-card p-2 text-card-foreground shadow-xl ring-1 ring-border/50 " \
                        "sm:rounded-lg sm:p-3 md:rounded-3xl md:p-4 dark:bg-muted"
      element :clip, "h-full w-full overflow-hidden"
      element :body, "flex h-full flex-col"
      element :header, "flex flex-col space-y-1.5 p-6"
      element :header_row, "flex items-start justify-between"
      element :content, "grow overflow-hidden px-4 pt-0 pb-6"
      element :footer, "flex items-center px-4 pt-0 pb-4"
    end
  end
end
