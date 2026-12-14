# frozen_string_literal: true

module Community
  module AstryxComponentNumberInput
    # The control's class scopes the item's stylesheet, which holds the
    # look in the base layer: the box and its edge, focus, hover, status,
    # refusal and disabled looks, the icon, the input, the units, the end
    # controls, the stepper column and the refusal's status.
    class Style < Poetry::Core::Style
      base "astryx-component-number-input"

      element :box, "astryx-component-number-input-box"
      element :icon, ""
      element :input, ""
      element :units, ""
      element :clear, ""
      element :status, ""
      element :invalid_glyph, ""
      element :steppers, ""
      element :increment, ""
      element :decrement, ""
      element :value, ""
      element :error, ""
      element :error_message, ""
      element :alert, ""
      element :glyph_template, ""
      element :width, ""
    end
  end
end
