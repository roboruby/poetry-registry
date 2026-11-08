# frozen_string_literal: true

module Community
  module ReactAriaCssDatepicker
    # The root carries the scope classes of the restyles it composes; the
    # field row, the button and the popover panel are dressed in the item's
    # stylesheet (react-aria-css-datepicker), over Poetry's data-slots.
    class Style < Poetry::Core::Style
      base "react-aria-css-datepicker react-aria-css-form react-aria-css-datefield block max-w-full"
    end
  end
end
