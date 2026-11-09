# frozen_string_literal: true

module Community
  module ReactAriaTailwindGridlist
    # Style dictionary for the grid list. React Aria's Tailwind classes
    # keep their sizes and radii; the neutrals map to background, border,
    # foreground and muted tokens. The row's colour states (the dark-mode
    # rule, the selected tint, hover, disabled, the focus ring) live in the
    # item's css so their order is explicit.
    class Style < Poetry::Core::Style
      base "relative rounded-lg border border-border bg-background text-foreground outline-none " \
           "focus-visible:outline-2 focus-visible:outline-ring " \
           "data-[orientation=vertical]:w-50 data-[orientation=vertical]:max-w-full data-[orientation=vertical]:overflow-auto " \
           "data-[orientation=horizontal]:flex data-[orientation=horizontal]:w-full data-[orientation=horizontal]:max-w-125 " \
           "data-[orientation=horizontal]:flex-row data-[orientation=horizontal]:flex-nowrap data-[orientation=horizontal]:overflow-x-auto " \
           "data-empty:flex data-empty:items-center data-empty:justify-center data-empty:text-sm data-empty:italic"

      element :section, "block"
      element :header, "-mt-px block border-y border-border bg-muted/60 px-4 py-1 text-sm font-semibold " \
                       "text-muted-foreground backdrop-blur-md supports-[-moz-appearance:none]:bg-muted"
      element :item_vertical, "relative flex cursor-default gap-3 border-t px-3 py-2 text-sm select-none " \
                              "first:rounded-t-lg first:border-t-0 last:rounded-b-lg"
      element :item_horizontal, "relative flex shrink-0 cursor-default gap-3 border-l px-3 py-2 text-sm select-none " \
                                "first:rounded-s-lg first:border-l-0 last:rounded-e-lg"
      element :cell, "contents"
      element :selection, "flex items-center"
    end
  end
end
