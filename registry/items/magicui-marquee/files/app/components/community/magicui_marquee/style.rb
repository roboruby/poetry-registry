# frozen_string_literal: true

module Community
  module MagicuiMarquee
    # Style dictionary for the marquee: the original's padding around the
    # loop and, standing vertical, a column that fills its parent's height
    # and is as wide as its cards, as the original's is, so two columns
    # side by side sit together. The loop, the gap and the pauses are
    # poetry_marquee's; whether a hover pauses lives in this item's
    # stylesheet.
    class Style < Poetry::Core::Style
      base "flex w-full min-w-0 flex-col p-2 data-[vertical]:h-full data-[vertical]:w-auto"
      element :marquee, "min-h-0 flex-1"
    end
  end
end
