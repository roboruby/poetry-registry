# frozen_string_literal: true

module Community
  module AstryxComponentFieldStatus
    # The root's look is the item's stylesheet, in the base layer; the detached
    # row is a flex line of a glyph box one text line tall and the message.
    class Style < Poetry::Core::Style
      base "astryx-component-field-status"

      element :content, "flex items-start gap-1"
      element :icon, "inline-flex h-5 shrink-0 items-center"
    end
  end
end
