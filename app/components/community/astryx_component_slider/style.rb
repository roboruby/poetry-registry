# frozen_string_literal: true

module Community
  module AstryxComponentSlider
    # The class the item's stylesheet reads: the row, the track, the fill,
    # the thumbs and their value bubble, the ticks and the text are rules on
    # this class, the row's data attributes and the slots Poetry's slider
    # and the row's parts carry.
    class Style < Poetry::Core::Style
      base "astryx-component-slider"

      element :control, ""
      element :marks, ""
      element :mark, ""
      element :mark_label, ""
      element :text, ""
      element :reserve, ""
      element :value, ""
      element :required, ""
      element :reason, ""
    end
  end
end
