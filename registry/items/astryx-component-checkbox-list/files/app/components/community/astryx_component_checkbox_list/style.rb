# frozen_string_literal: true

module Community
  module AstryxComponentCheckboxList
    # The class the item's stylesheet reads: the row's hit area, its hover,
    # press and checked tint, and its focus ring are rules on this class
    # and the data attributes beside it. A row's box wears the checkbox
    # input item's class, so that item's look applies to it.
    class Style < Poetry::Core::Style
      base "astryx-component-checkbox-list"

      element :trigger, ""
      element :label, ""
      element :box, "astryx-component-checkbox-input"
      element :description, ""
      element :reason, ""
      element :blank, ""
      element :bubble, "astryx-component-tooltip"
    end
  end
end
