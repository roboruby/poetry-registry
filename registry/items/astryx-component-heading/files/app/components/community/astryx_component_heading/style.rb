# frozen_string_literal: true

module Community
  module AstryxComponentHeading
    # The text's class, which carries colour, weight, display, clamp, wrapping
    # and decoration, and the heading's own for the level scale in the item's
    # stylesheet.
    class Style < Poetry::Core::Style
      base "astryx-component-text astryx-component-heading"
    end
  end
end
