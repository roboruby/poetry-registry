# frozen_string_literal: true

module Community
  module AstryxComponentLink
    # The class the item's stylesheet reads: the link's look (its box,
    # colour roles, underline, focus ring and press) is a rule on this class
    # and the data attributes beside it, so the anchor, the disabled anchor
    # and the button all take it. The text shrinks in its row, the icon is
    # the original's 12px glyph at a 1.5 stroke, the tooltip's wrapper takes
    # no box, and its bubble wears the tooltip restyle.
    class Style < Poetry::Core::Style
      base "astryx-component-link"

      element :label, "min-w-0"
      element :icon, "size-3 shrink-0 stroke-[1.5px]"
      element :tooltip, "contents"
      element :bubble, "astryx-component-tooltip"
    end
  end
end
