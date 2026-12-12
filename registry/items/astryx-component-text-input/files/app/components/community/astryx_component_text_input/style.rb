# frozen_string_literal: true

module Community
  module AstryxComponentTextInput
    # The control's class scopes the item's stylesheet, which holds the
    # look in the base layer: the box and its edge, focus, hover, status and
    # disabled looks, the icon, the input, the spinner, the clear button and
    # the status glyph.
    class Style < Poetry::Core::Style
      base "astryx-component-text-input"

      element :box, "astryx-component-text-input-box"
      element :icon, ""
      element :input, ""
      element :spinner, ""
      element :clear, ""
      element :status, ""
      element :error_message, ""
      element :announcement, ""
      element :glyph_template, ""
      element :fallback_template, ""
    end
  end
end
