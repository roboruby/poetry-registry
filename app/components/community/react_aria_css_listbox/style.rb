# frozen_string_literal: true

module Community
  module ReactAriaCssListbox
    # Style dictionary for the list box. React Aria's theme variables map to
    # Poetry tokens: overlay background to popover, the border and header
    # greys to border and muted, the highlight to primary, the focus ring
    # to ring, disabled text to muted-foreground. The separators between
    # items and the joined corners of adjacent selected items live in the
    # item's css (sibling selectors).
    class Style < Poetry::Core::Style
      base "box-border overflow-auto text-sm text-popover-foreground outline-none [forced-color-adjust:none]"

      variant :variant, {
        default: "flex w-full max-w-62.5 min-h-25 max-h-75 flex-col rounded-xl border-[0.5px] border-border bg-popover " \
                 "focus-visible:outline-solid focus-visible:outline-2 focus-visible:-outline-offset-1 focus-visible:outline-ring " \
                 "data-empty:items-center data-empty:justify-center data-empty:italic",
        dropdown: "block w-full max-h-[inherit] rounded-[inherit] data-empty:min-h-8 data-empty:p-2"
      }

      element :empty, "text-popover-foreground"
      element :section, "block"
      element :header, "sticky -top-px z-2 cursor-default select-none border-y-[0.5px] border-border bg-muted px-4 py-1 " \
                       "text-xs font-semibold text-foreground"
      element :dropdown_header, "sticky -top-px z-2 cursor-default select-none border-y-[0.5px] border-border bg-muted py-1 pr-4 pl-7 " \
                                "text-xs font-semibold text-foreground"
      element :item, "group/item relative mx-1 box-border flex min-h-8 cursor-default flex-col justify-center rounded-lg px-3 py-1 " \
                     "text-popover-foreground outline-none transition-[background-color,color,border-radius] duration-200 " \
                     "[-webkit-tap-highlight-color:transparent] motion-reduce:transition-none " \
                     "not-data-disabled:active:bg-accent focus-visible:z-2 focus-visible:outline-solid focus-visible:outline-2 " \
                     "focus-visible:-outline-offset-2 focus-visible:outline-ring " \
                     "data-selected:bg-primary data-selected:text-primary-foreground " \
                     "data-selected:not-data-disabled:active:bg-primary/90 " \
                     "data-selected:focus-visible:-outline-offset-4 data-selected:focus-visible:outline-primary-foreground " \
                     "data-disabled:text-muted-foreground/70 leading-[normal]"
      element :dropdown_item, "group/item relative mx-1 box-border flex min-h-8 cursor-default flex-col justify-center rounded-lg " \
                              "py-[calc((--spacing(8)-1lh)/2)] pr-3 pl-6 font-medium text-popover-foreground outline-none " \
                              "[-webkit-tap-highlight-color:transparent] first-of-type:mt-1 last-of-type:mb-1 " \
                              "not-data-disabled:active:bg-accent focus:bg-primary focus:text-primary-foreground " \
                              "data-disabled:text-muted-foreground/70"
      element :label, "font-medium"
      # The original sets its items in a font shorthand, a normal line box for
      # the label and the description alike.
      element :description, "text-xs leading-[normal]"
      element :check, "absolute top-1/2 left-1 hidden size-4 -translate-y-1/2 group-data-selected/item:flex " \
                      "[&_svg]:size-4 [&_svg]:stroke-3"
      element :loader, "flex h-6 w-full shrink-0 items-center justify-center"
      element :sentinel, "relative size-px shrink-0"
    end
  end
end
