# frozen_string_literal: true

module Community
  module MotionPrimitivesMorphingPopover
    # Style dictionary for the morphing popover: a root that centres the
    # absolutely placed panel over the trigger, the trigger hidden (its box
    # kept) while the panel covers it, and the original's panel: rounded,
    # bordered, popover-coloured, shadowed, clipping what it holds.
    class Style < Poetry::Core::Style
      base "relative flex items-center justify-center"

      element :trigger, "data-open:invisible"
      element :content, "absolute z-50 overflow-hidden rounded-md border bg-popover p-2 text-popover-foreground " \
                        "shadow-md outline-none"
    end
  end
end
