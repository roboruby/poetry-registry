# frozen_string_literal: true

module Community
  module MagicuiAnimatedThemeToggler
    # Style dictionary for the theme toggler: the Button's ghost icon look,
    # and the two glyphs that trade places off the root's .dark class.
    class Style < Poetry::Core::Style
      base "shrink-0"

      element :moon, "inline-flex dark:hidden"
      element :sun, "hidden dark:inline-flex"
      element :glyph, "size-4"
    end
  end
end
