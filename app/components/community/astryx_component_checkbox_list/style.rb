# frozen_string_literal: true

module Community
  module AstryxComponentCheckboxList
    # The class the item's stylesheet reads: the row's hit area, its hover,
    # press and checked tint, and its focus ring are rules on this class
    # and the data attributes beside it. A row's box is the checkbox
    # input item, which brings its own look.
    class Style < Poetry::Core::Style
      base "astryx-component-checkbox-list"

      element :trigger, ""
      element :label, ""
      element :description, ""
      element :reason, ""
      element :blank, ""
      element :bubble, "astryx-component-tooltip"
    end
  end
end
