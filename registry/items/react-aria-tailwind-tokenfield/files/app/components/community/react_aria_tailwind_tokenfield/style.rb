# frozen_string_literal: true

module Community
  module ReactAriaTailwindTokenfield
    # Style dictionary: the css port's classes plus the item's scope class
    # and the react-aria-tailwind-field restyle for label and description.
    # The surface's border, ring and the pill colours are the item's
    # stylesheet, keyed on the css port's data-slot names, so pills the
    # controller builds look the same.
    class Style < Poetry::Core::Style
      base "react-aria-tailwind-tokenfield react-aria-tailwind-field flex w-full min-w-0 flex-col font-sans"

      element :input, "block w-full min-w-0 cursor-text whitespace-pre-wrap break-words text-sm text-foreground"
      element :token, "cursor-default whitespace-nowrap"
    end
  end
end
