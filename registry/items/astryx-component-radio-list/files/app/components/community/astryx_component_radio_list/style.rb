# frozen_string_literal: true

module Community
  module AstryxComponentRadioList
    # The class the item's stylesheet reads: the row's hit area, the circle's
    # focus ring and the native radio laid over the circle are rules on this
    # class and the data attributes beside it. The circle is the radio
    # indicator item, which brings its own look.
    class Style < Poetry::Core::Style
      base "astryx-component-radio-list"

      element :trigger, ""
      element :label, ""
      element :description, ""
      element :reason, ""
      element :control, ""
      element :input, ""
      element :bubble, "astryx-component-tooltip"
    end
  end
end
