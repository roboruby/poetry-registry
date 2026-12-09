# frozen_string_literal: true

module Community
  module ReactAriaCssDaterangepicker
    # Style dictionary for the date range picker. React Aria's theme
    # variables map to Poetry tokens: the field background to background,
    # the border to input, the focus ring to ring. The inset shadow, the
    # unset date-field chrome and the focus outline live in the item's css
    # (they meet Poetry's own date-field and button classes).
    class Style < Poetry::Core::Style
      base "flex w-fit max-w-full flex-col text-foreground"

      # min-w-0 lets the field's column shrink below the two dates' width, so
      # a range wider than its frame (a date and a time at each end on a
      # phone) scrolls inside the group, as the original's group does.
      element :control, "relative w-fit min-w-0 max-w-full"
      # pe-14: the end date's 1.75rem margin, the 24px button and the 4px
      # padding after it, as the original's group lays them out.
      element :group, "flex h-8 w-fit min-w-55 max-w-full cursor-text items-center overflow-clip whitespace-nowrap " \
                      "rounded-lg border border-input bg-background ps-3 pe-14 text-sm text-foreground"
      element :fields, "flex w-fit flex-1 items-center overflow-x-auto overflow-y-clip"
      element :dash, "px-1"
      element :button, "absolute end-1 top-1 size-6 rounded-md p-0 transition-[scale,background-color] duration-200 " \
                       "active:scale-90 motion-reduce:transition-none"
      element :button_icon, "size-4"
      element :popover, "w-auto"
    end
  end
end
