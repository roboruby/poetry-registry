# frozen_string_literal: true

module Community
  module CultUiTypewriter
    # The typewriter's classes: an inline line, the screen reader's copy
    # visually hidden, and the original's bar, one pixel wide and twenty
    # tall, set a little low. The bar stays dark on any surface, as the
    # original's does; it blinks in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "inline"

      element :reader, "sr-only"
      element :display, "inline"
      element :cursor, "dark inline-block h-5 w-px translate-y-1 bg-background"
    end
  end
end
