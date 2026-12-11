# frozen_string_literal: true

module Community
  module AstryxComponentCheckIndicator
    # The look is the item's stylesheet, keyed on the root's data attributes.
    # The icon restyle's class on the root draws the glyph at its 1.5 stroke.
    class Style < Poetry::Core::Style
      base "astryx-component-check-indicator astryx-component-icon"
    end
  end
end
