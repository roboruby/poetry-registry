# frozen_string_literal: true

module Community
  module ReactAriaTailwindColorfield
    # Style dictionary for the colour field. The root wears the
    # react-aria-tailwind-field class, whose stylesheet gives the label,
    # description, error and bordered input the Tailwind Field look.
    class Style < Poetry::Core::Style
      base "react-aria-tailwind-field react-aria-tailwind-colorfield w-full min-w-0"

      element :field, "w-full"
      element :input, "w-full"
    end
  end
end
