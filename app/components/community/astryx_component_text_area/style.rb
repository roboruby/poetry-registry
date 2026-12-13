# frozen_string_literal: true

module Community
  module AstryxComponentTextArea
    # The control's class scopes the item's stylesheet, which holds the
    # look in the base layer: the box and its edge, focus, hover, status and
    # disabled looks, the icon, the textarea, the end slot, the counter and
    # the status glyph.
    class Style < Poetry::Core::Style
      base "astryx-component-text-area"

      element :box, "astryx-component-text-area-box"
      element :icon, ""
      element :input, ""
      element :end_slot, ""
      element :spinner, ""
      element :status, ""
      element :counter, ""
      element :counter_icon, ""
      element :counter_value, ""
      element :error_message, ""
      element :announcement, ""
      element :alert, ""
      element :glyph_template, ""
      element :fallback_template, ""
    end
  end
end
