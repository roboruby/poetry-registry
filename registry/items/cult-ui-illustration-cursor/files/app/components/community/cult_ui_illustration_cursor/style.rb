# frozen_string_literal: true

module Community
  module CultUiIllustrationCursor
    # Style dictionary for the cursor: an absolute, pointer-less root, a
    # flex float holding the arrow and the pill, both in the one colour the
    # root carries. The side is the root's data-side. The fade-in and its
    # reduced-motion rest are in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "group/cursor pointer-events-none absolute"

      element :float, "flex items-start text-(--cult-ui-illustration-cursor-color) will-change-transform"

      element :glyph, "block shrink-0 group-data-[side=right]/cursor:-scale-x-100"

      element :label, "mt-[10px] ml-[-2px] rounded-[4px] bg-(--cult-ui-illustration-cursor-color) px-[7px] py-[2px] text-[12px] font-medium whitespace-nowrap text-white group-data-[side=right]/cursor:ml-0 group-data-[side=right]/cursor:mr-[-2px]"
    end
  end
end
