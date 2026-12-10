# frozen_string_literal: true

module Community
  module AstryxComponentButtonGroup
    # The root is an inline row, as the original's; the joins, the dividers,
    # the shadows and the disabled look are in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "astryx-component-button-group inline-flex"
    end
  end
end
