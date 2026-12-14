# frozen_string_literal: true

module Community
  module AstryxComponentCheckboxInput
    # The root's class scopes the item's stylesheet, which holds the look:
    # the row, the box over Poetry's checkbox and its marks, the label
    # column, the spinner over the box and the hit area. The row keeps a
    # class of its own, since with a disabled message it is the tooltip's
    # trigger and takes the tooltip's slot.
    class Style < Poetry::Core::Style
      base "astryx-component-checkbox-input"

      element :row, "astryx-component-checkbox-input-row"
      element :box, ""
      element :marks, ""
      element :text, ""
      element :label, ""
      element :description, ""
      element :spinner, ""
      element :reason, ""
      element :status_template, ""
      element :bubble, "astryx-component-tooltip"
    end
  end
end
