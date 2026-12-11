# frozen_string_literal: true

module Community
  module AstryxComponentMoreMenu
    # The wrapper round the trigger carries the button and icon restyles'
    # classes, so the three-dot button, its glyph and the menu's own
    # trigger take the original's look.
    class Style < Poetry::Core::Style
      base "astryx-component-more-menu astryx-component-button astryx-component-icon inline-flex"
    end
  end
end
