# frozen_string_literal: true

module Community
  module CultUiMergingBubbles
    # Style dictionary for the merging bubbles: an inline box that shrinks
    # with its container, the drawing, and the plus and icon boxes placed by
    # percentage of the box's width.
    class Style < Poetry::Core::Style
      base "relative inline-flex max-w-full items-center justify-center"

      element :drawing, "h-auto max-w-full overflow-visible"
      element :plus, "absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 leading-none font-light " \
                     "text-foreground/40 select-none"
      element :icon, "absolute top-1/2 flex aspect-square -translate-x-1/2 -translate-y-1/2 items-center justify-center " \
                     "[&>svg]:h-full [&>svg]:w-full"
      element :start_icon, "left-[28%]"
      element :end_icon, "left-[72%]"
    end
  end
end
