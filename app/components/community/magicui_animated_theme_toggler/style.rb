# frozen_string_literal: true

module Community
  module MagicuiAnimatedThemeToggler
    # Style dictionary for the theme toggler: Poetry's Button worn as the
    # original's bare button (no padding, corners or hover paint, the box
    # hugging a 24 px glyph; Poetry's focus ring stays), and the two glyphs
    # that trade places off the root's .dark class.
    class Style < Poetry::Core::Style
      base "size-auto shrink-0 rounded-none hover:bg-transparent"

      element :moon, "inline-flex dark:hidden"
      element :sun, "hidden dark:inline-flex"
      element :glyph, "size-6"
    end
  end
end
