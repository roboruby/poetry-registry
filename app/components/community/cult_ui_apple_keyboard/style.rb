# frozen_string_literal: true

module Community
  module CultUiAppleKeyboard
    # Style dictionary for the keyboard: the original's geometry (the case's
    # padding and corners, the key heights, the gaps between keys, the type
    # sizes of every legend). The hardware's colours and the pressed look of a
    # key are in the item's stylesheet, keyed by slot.
    class Style < Poetry::Core::Style
      # The scroll region: the keyboard is wider than a narrow container.
      base "block w-full overflow-x-auto focus-visible:outline-2 focus-visible:outline-offset-2 " \
           "focus-visible:outline-ring"

      element :case, "mx-auto w-max rounded-xl p-2 sm:rounded-2xl sm:p-2.5 md:p-3"
      element :row, "mb-[3px] flex gap-[3px] sm:mb-1 sm:gap-1"
      element :last_row, "flex items-end gap-[3px] sm:gap-1"
      element :arrows, "flex items-center gap-[3px] sm:gap-1"
      element :arrow_stack, "flex flex-col gap-[1px]"

      element :key, "flex shrink-0 cursor-default flex-col items-center justify-center rounded-[4px] border-0 " \
                    "text-sm font-normal select-none sm:text-base transition-all duration-75 ease-out " \
                    "active:scale-[0.98]"
      element :space, "h-10 w-[100px] shrink-0 cursor-default rounded-[4px] select-none transition-all duration-75 " \
                      "active:scale-[0.98] sm:h-11 sm:w-[140px] md:h-12 md:w-[280px]"
      element :touch_id, "flex h-10 w-10 shrink-0 cursor-default items-center justify-center overflow-hidden " \
                         "rounded-[4px] select-none transition-all duration-75 active:scale-[0.98] sm:h-11 " \
                         "sm:w-11 md:h-12 md:w-12"
      element :touch_ring, "size-7 rounded-full border-2 bg-transparent sm:size-8 md:size-9"

      element :symbol, "text-[10px] leading-none font-light sm:text-[11px]"
      element :char, "block"
      element :legend, "text-[10px] font-normal sm:text-[11px]"
      element :secondary, "mt-3 text-[7px] leading-none font-light sm:text-[8px]"
      element :icons, "flex items-center justify-center"
      element :icon, "shrink-0"
      element :caps_dot, "absolute top-2 left-1.5 size-1 rounded-full"
    end
  end
end
