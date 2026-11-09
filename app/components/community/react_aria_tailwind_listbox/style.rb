# frozen_string_literal: true

module Community
  module ReactAriaTailwindListbox
    # Style dictionary for the scope wrapper. The look itself lives in the
    # item's stylesheet, scoped to .react-aria-tailwind-listbox and reaching
    # the composed react-aria-css-listbox through its data-slot parts.
    class Style < Poetry::Core::Style
      base "react-aria-tailwind-listbox flex min-w-0 flex-col"

      variant :variant, {
        default: "w-50 max-w-full",
        dropdown: "w-full"
      }
    end
  end
end
