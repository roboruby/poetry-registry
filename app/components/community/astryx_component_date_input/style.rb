# frozen_string_literal: true

module Community
  module AstryxComponentDateInput
    # The control's class scopes the item's stylesheet, which holds the
    # look in the base layer: the box and its edge, focus, hover, status,
    # rejected and disabled looks, the calendar button, the input and the
    # end controls. The panel's class narrows Poetry's popover to the
    # calendar's own width.
    class Style < Poetry::Core::Style
      base "astryx-component-date-input"

      element :box, "astryx-component-date-input-box"
      element :toggle, ""
      element :input, ""
      element :spinner, ""
      element :clear, ""
      element :status, ""
      element :entry_glyph, ""
      element :entry_error, ""
      element :value, ""
      element :alert, ""
      element :glyph_template, ""
      element :panel, "astryx-component-date-input-panel"
    end
  end
end
