# frozen_string_literal: true

module Community
  module KiboUiRating
    # The rating's classes: a tight row of round buttons in the text
    # colour, each icon filled while its star carries data-filled, the fill
    # easing over 200ms, and a ring outside the focused star.
    class Style < Poetry::Core::Style
      base "inline-flex items-center gap-0.5"

      element :star, "cursor-pointer rounded-full p-0.5 focus:outline-hidden focus-visible:ring-2 focus-visible:ring-ring " \
                     "focus-visible:ring-offset-2 focus-visible:ring-offset-background disabled:cursor-default " \
                     "[&[data-filled]>svg]:fill-current"
      element :icon, "transition-colors duration-200"
    end
  end
end
