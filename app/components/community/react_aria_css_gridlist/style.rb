# frozen_string_literal: true

module Community
  module ReactAriaCssGridlist
    # Style dictionary for the grid list. React Aria's theme variables map
    # to Poetry tokens: the card's overlay background to card, the header
    # greys to muted and border, the focus ring to ring, disabled text to
    # muted-foreground; the empty text keeps the grid's own colour, as the
    # original's does. The grid template, the card shadow, the selected
    # ring and the checkbox backdrop live in the item's css (custom
    # properties and pseudo-elements).
    class Style < Poetry::Core::Style
      base "box-border w-full min-h-25 max-h-125 overflow-auto rounded-lg p-2 scroll-p-2 text-card-foreground " \
           "outline-none [forced-color-adjust:none] focus-visible:outline-2 focus-visible:outline-ring " \
           "data-empty:flex data-empty:items-center data-empty:justify-center data-empty:italic"

      element :section, "grid w-full justify-center gap-4 not-first:mt-4"
      element :header, "sticky -top-2 z-2 col-span-full cursor-default select-none rounded-lg border-[0.5px] border-border " \
                       "bg-muted px-4 py-1 text-base font-medium text-foreground"
      element :item, "group/item relative box-border min-w-0 max-w-62.5 cursor-default overflow-clip rounded-lg bg-card " \
                     "text-sm text-card-foreground outline-none transition-[scale] duration-200 " \
                     "[-webkit-tap-highlight-color:transparent] motion-reduce:transition-none " \
                     "not-data-disabled:active:scale-[0.98] focus-visible:outline-2 focus-visible:outline-offset-2 " \
                     "focus-visible:outline-ring data-disabled:text-muted-foreground"
      element :cell, "flex min-w-0 flex-col gap-2 pb-4"
      element :selection, "absolute top-4 left-4 z-1 flex"
      element :image, "block w-full shrink-0 object-cover pb-2 select-none"
      # The original's font shorthand sets a normal line (17px at 14px).
      element :title, "line-clamp-3 px-4 font-medium leading-[normal]"
      element :description, "line-clamp-3 px-4 text-xs leading-[normal]"
      element :loader, "col-span-full flex h-6 w-full items-center justify-center"
    end
  end
end
