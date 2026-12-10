# frozen_string_literal: true

module Community
  module CultUiFamilyButton
    # The family button's classes: four nested borders (radius 24, 23, 22
    # and 21), a box that centres its content with the toggle over its
    # bottom edge, and the toggle's two faces. The colours and every motion
    # live in the item's stylesheet, keyed on data-state.
    class Style < Poetry::Core::Style
      base "group/cult-ui-family-button inline-block"

      element :frame, "rounded-[24px] border shadow-sm"
      element :ring, "rounded-[23px] border"
      element :ring_inner, "rounded-[22px] border"
      element :inner, "flex items-center justify-center rounded-[21px] border"
      element :box, "relative z-10 flex w-full flex-col items-center border shadow-lg"
      element :content, "min-w-0 max-w-full"
      element :toggle, "group/cult-ui-family-button-toggle absolute bottom-[6px] left-1/2 -translate-x-1/2 cursor-pointer " \
                       "rounded-full outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50"
      element :plus, "block rounded-[24px] border p-[10px] shadow-2xl " \
                     "group-aria-expanded/cult-ui-family-button-toggle:hidden"
      element :close, "hidden rounded-full border p-[10px] shadow-2xl " \
                      "group-aria-expanded/cult-ui-family-button-toggle:block"
      element :plus_icon, "size-7"
      element :close_icon, "size-7"
    end
  end
end
