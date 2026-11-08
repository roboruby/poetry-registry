# frozen_string_literal: true

module Community
  module CultUiRollingNumber
    # The rolling number's classes: an inline number like the original's
    # span, with the screen reader's copy visually hidden.
    class Style < Poetry::Core::Style
      element :reader, "sr-only"
    end
  end
end
