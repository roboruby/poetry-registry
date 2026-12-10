# frozen_string_literal: true

module Community
  module AstryxComponentToken
    # The class the item's stylesheet reads: the token's box, colours,
    # sizes and states are rules on this class and the data attributes
    # beside it, so the span, the link and the disabled anchor look alike.
    # The parts carry their geometry here: the control and the label shrink
    # in the row, the label and the end content cut what does not fit, and
    # the remove button is the original's 16px circle around a 12px X at a
    # 1.5 stroke.
    class Style < Poetry::Core::Style
      base "astryx-component-token"

      element :control, "inline-flex min-w-0 items-center overflow-hidden"
      element :label, "min-w-0 truncate"
      element :end, "inline-flex min-w-0 items-center overflow-hidden empty:hidden"
      element :remove, "relative inline-flex size-4 shrink-0 items-center justify-center rounded-full p-0"
      element :remove_icon, "size-3 shrink-0 stroke-[1.5px]"
    end
  end
end
