# frozen_string_literal: true

module Community
  module AstryxComponentKbd
    # The root carries the item's class alone: the row and each key's look
    # are in the item's stylesheet, in the base layer, so a host's utilities
    # on the root still win.
    class Style < Poetry::Core::Style
      base "astryx-component-kbd"
    end
  end
end
