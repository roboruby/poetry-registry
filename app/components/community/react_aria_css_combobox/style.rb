# frozen_string_literal: true

module Community
  module ReactAriaCssCombobox
    # Style dictionary for the combo box. React Aria's theme variables map to
    # Poetry tokens: the field background to background, the border to
    # input, the FieldButton's tint to secondary, the focus ring to ring.
    # The input's inset shadow and the popup's padding live in the item's
    # css (they meet Poetry's own input and popover classes).
    class Style < Poetry::Core::Style
      base "flex w-50 max-w-full flex-col text-foreground"

      element :field, "flex h-8 w-full items-center"
      element :input, "h-8 min-h-8 rounded-lg bg-background ps-3 pe-9 text-sm"
      element :button, "-ms-7 size-6 shrink-0 rounded-md p-0 transition-[scale,background-color] duration-200 " \
                       "active:scale-90 motion-reduce:transition-none"
      element :button_icon, "size-4"
      element :value, "mt-1 text-xs text-foreground"
      element :popover, "max-h-75 overflow-hidden"
      element :list, "max-h-75"
      element :announcer, "sr-only"
    end
  end
end
