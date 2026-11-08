# frozen_string_literal: true

module Community
  module ReactAriaCssColorfield
    # Style dictionary for the colour field. The root wears the
    # react-aria-css-form class, which gives the label, description and
    # error React Aria's type and spacing; the inset look of the input
    # lives in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "react-aria-css-form community-react-aria-css-colorfield w-full min-w-0"

      element :field, "w-full"
      element :input, "w-full"
    end
  end
end
