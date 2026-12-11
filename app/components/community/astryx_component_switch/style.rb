# frozen_string_literal: true

module Community
  module AstryxComponentSwitch
    # The root's class scopes the item's stylesheet, which holds the look:
    # the row, the track and thumb over Poetry's switch, the label column and
    # the spinner in the thumb. The row keeps a class of its own, since with
    # a disabled message it is the tooltip's trigger and takes the tooltip's
    # slot.
    class Style < Poetry::Core::Style
      base "astryx-component-switch"

      element :row, "astryx-component-switch-row"
      element :box, ""
      element :spinner, ""
      element :status, "sr-only"
      element :text, ""
      element :label_row, ""
      element :label, ""
      element :description, ""
      element :reason, ""
      element :bubble, "astryx-component-tooltip"
    end
  end
end
