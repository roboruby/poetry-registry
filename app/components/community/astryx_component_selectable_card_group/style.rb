# frozen_string_literal: true

module Community
  module AstryxComponentSelectableCardGroup
    # The class the item's stylesheet reads: the group's row that wraps, or
    # its column, is a rule on this class and data-orientation. The cards
    # are the selectable card item, which brings its own look.
    class Style < Poetry::Core::Style
      base "astryx-component-selectable-card-group"

      element :blank, ""
    end
  end
end
