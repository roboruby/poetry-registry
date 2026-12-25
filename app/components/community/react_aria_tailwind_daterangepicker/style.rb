# frozen_string_literal: true

module Community
  module ReactAriaTailwindDaterangepicker
    # Style dictionary for the Tailwind date range picker. The field surface
    # (FieldGroup's border, hover, focus, invalid and disabled colours), the
    # unset date-field chrome, the dash and the FieldButton look live in the
    # item's css, since they meet Poetry's own date-field and button classes.
    # The base carries the scope class the item css keys on.
    class Style < Poetry::Core::Style
      base "react-aria-tailwind-daterangepicker flex w-fit max-w-full flex-col gap-1 font-sans text-foreground"

      # min-w-0: the control is an item of Field's grid, and without it a
      # parent narrower than the dates is overflowed, not scrolled inside.
      element :control, "w-fit max-w-full min-w-0"
      element :group, "flex h-9 w-auto min-w-52 max-w-full cursor-text items-center overflow-hidden rounded-lg " \
                      "border bg-background text-sm text-foreground"
      element :fields, "flex w-fit flex-1 items-center overflow-x-auto overflow-y-clip [scrollbar-width:none]"
      element :button, "me-1 size-6 shrink-0 rounded-md p-0"
      element :button_icon, "size-4"
      element :popover, "w-auto p-2"
    end
  end
end
