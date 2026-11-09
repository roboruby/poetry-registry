# frozen_string_literal: true

module Community
  module ReactAriaTailwindDatepicker
    # The root carries the scope classes of the merged Tailwind restyles it
    # composes (field, datefield); the field row and its calendar button are
    # dressed in the item's stylesheet, the panel through content_class.
    class Style < Poetry::Core::Style
      base "react-aria-tailwind-datepicker react-aria-tailwind-field react-aria-tailwind-datefield " \
           "group flex flex-col gap-1 font-sans max-w-full"
    end
  end
end
