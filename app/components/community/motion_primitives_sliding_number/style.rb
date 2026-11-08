# frozen_string_literal: true

module Community
  module MotionPrimitivesSlidingNumber
    # The sliding number's classes: a row of one-character windows, each
    # clipping a column of figures stacked over the same box, with the
    # screen reader's copy visually hidden.
    class Style < Poetry::Core::Style
      base "flex items-center"

      element :reader, "sr-only"
      element :display, "flex items-center"
      element :integer, "flex flex-row-reverse items-center"
      element :decimals, "flex items-center"
      element :digit, "relative inline-block w-[1ch] overflow-x-visible overflow-y-clip leading-none tabular-nums"
      element :sizer, "invisible block"
      element :numeral, "absolute inset-0 flex items-center justify-center"
    end
  end
end
