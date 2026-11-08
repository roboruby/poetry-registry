# frozen_string_literal: true

module Community
  module SupabaseRealtimeCursorNextjs
    # Style dictionary: each cursor is a click-through layer fixed at the
    # viewport's top left and moved by an inline transform, gliding over
    # 20ms as in the original (no glide under reduced motion). Its colour
    # is the user's, a custom property the item's stylesheet reads.
    class Style < Poetry::Core::Style
      base "block"

      element :cursor, "pointer-events-none fixed top-0 left-0 z-50 transition-transform duration-[20ms] ease-in-out " \
                       "motion-reduce:transition-none"
      element :icon, "block size-[30px] fill-current"
      element :name, "mt-1 rounded-sm px-2 py-1 text-center text-xs font-bold"
    end
  end
end
