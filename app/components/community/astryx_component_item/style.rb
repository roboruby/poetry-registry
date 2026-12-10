# frozen_string_literal: true

module Community
  module AstryxComponentItem
    # The class the item's stylesheet reads: the row's look (density,
    # alignment, layout, the label and description type, the hover, press,
    # selected and disabled states, and the focus ring) is a rule on this
    # class and the data attributes beside it, over Poetry's item parts.
    class Style < Poetry::Core::Style
      base "astryx-component-item"

      element :action, ""
      element :label, ""
      element :description, ""
      element :marker, ""
    end
  end
end
