# frozen_string_literal: true

module Community
  module AstryxComponentTimeInput
    # The control's class scopes the item's stylesheet, which holds the
    # look in the base layer: the box and its edge, focus, hover, status,
    # refusal and disabled looks, the clock, the input, the end controls
    # and the refusal's status.
    class Style < Poetry::Core::Style
      base "astryx-component-time-input"

      element :box, "astryx-component-time-input-box"
      element :icon, ""
      element :input, ""
      element :spinner, ""
      element :clear, ""
      element :status, ""
      element :invalid_glyph, ""
      element :value, ""
      element :error, ""
      element :error_message, ""
      element :alert, ""
      element :live, ""
      element :glyph_template, ""
    end
  end
end
