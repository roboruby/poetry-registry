# frozen_string_literal: true

module Community
  module CultUiPixelHeadingWord
    # The pixel heading's classes: a column with the heading over its
    # label; the heading takes the type its root is given, never selects
    # its text, eases between faces over 150 ms and rings on keyboard
    # focus; the label is small, spaced and muted, and fades in over 200 ms
    # while the heading is active. The faces themselves are the item's
    # stylesheet, keyed by data-face.
    class Style < Poetry::Core::Style
      base "inline-flex flex-col items-start gap-2"

      element :heading, "peer cursor-default select-none transition-all duration-150 focus-visible:ring-2 " \
                        "focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background " \
                        "focus-visible:outline-none"
      element :label, "text-xs tracking-widest text-muted-foreground uppercase opacity-0 transition-opacity " \
                      "duration-200 peer-data-[state=active]:opacity-100"
    end
  end
end
