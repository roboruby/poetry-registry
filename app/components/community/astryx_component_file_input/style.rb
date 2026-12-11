# frozen_string_literal: true

module Community
  module AstryxComponentFileInput
    # The control's class scopes the item's stylesheet, which holds the
    # look in the base layer: the box and its edge, the dropzone, the
    # focus, hover, drag, status, rejected, busy and disabled looks, the
    # glyph, the words and the end controls.
    class Style < Poetry::Core::Style
      base "astryx-component-file-input"

      element :box, "astryx-component-file-input-box"
      element :trigger, ""
      element :input, ""
      element :glyph, ""
      element :prompt, ""
      element :hint, ""
      element :names, ""
      element :spinner, ""
      element :status, ""
      element :rejection_glyph, ""
      element :clear, ""
      element :rejection, ""
      element :required, ""
      element :reason, ""
      element :width, ""
    end
  end
end
