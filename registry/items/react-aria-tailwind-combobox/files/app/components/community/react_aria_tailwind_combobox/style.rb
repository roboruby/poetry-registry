# frozen_string_literal: true

module Community
  module ReactAriaTailwindCombobox
    # Style dictionary for the scope wrapper. It carries the classes of the
    # looks it composes (react-aria-tailwind-field for the label, description
    # and error; react-aria-tailwind-popover for the popup;
    # react-aria-tailwind-listbox for its highlight fill tokens). The field
    # group, FieldButton and DropdownItem rules live in the item's
    # stylesheet, reaching the composed react-aria-css-combobox's parts.
    class Style < Poetry::Core::Style
      base "react-aria-tailwind-combobox react-aria-tailwind-field react-aria-tailwind-popover " \
           "react-aria-tailwind-listbox flex min-w-0 flex-col"
    end
  end
end
