# frozen_string_literal: true

module Community
  module CultUiSpeechBubble
    # The bubble's classes: a rounded pill in the foreground colour with the
    # background colour for its text, the tail pinned to its lower right
    # edge, and a muted block for the cursor. The pulse is in the item's
    # stylesheet.
    class Style < Poetry::Core::Style
      base "mr-12"

      element :body, "relative flex w-fit items-center rounded-full bg-foreground px-6 py-6 text-background " \
                     "transition-colors lg:px-10 lg:py-5"
      element :tail, "absolute right-[-17px] bottom-0 h-6 -rotate-5 transition-colors md:right-[-7px] md:h-auto " \
                     "lg:right-[-9px]"
      element :tail_path, "fill-foreground transition-colors"
      element :text, "relative text-base leading-[0.9] font-semibold tracking-[-0.06em] text-balance " \
                     "text-background md:text-2xl lg:text-[2rem]"
      element :cursor, "relative ml-2 hidden h-6 w-4 bg-muted-foreground md:block"
    end
  end
end
