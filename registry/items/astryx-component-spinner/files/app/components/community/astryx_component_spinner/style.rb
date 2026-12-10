# frozen_string_literal: true

module Community
  module AstryxComponentSpinner
    # The look is the item's stylesheet, keyed on the root's data-size and
    # data-shade.
    class Style < Poetry::Core::Style
      base "astryx-component-spinner"
    end
  end
end
