# frozen_string_literal: true

module Community
  module AstryxComponentCitation
    # The classes the item's stylesheet reads: the root (the label pill, or
    # a wrapper round Poetry's citation for the number variant), the
    # circle that holds the icon or image, and the text that gives way with
    # an ellipsis.
    class Style < Poetry::Core::Style
      base "astryx-component-citation"

      element :icon_wrap, "astryx-component-citation-icon-wrap"
      element :glyph, "size-3 stroke-[1.5px]"
      element :image, "astryx-component-citation-image size-3"
      element :text, "astryx-component-citation-text"
    end
  end
end
