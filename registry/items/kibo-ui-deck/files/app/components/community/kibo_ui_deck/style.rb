# frozen_string_literal: true

module Community
  module KiboUiDeck
    # The deck's classes: a box the cards fill, each card absolutely placed
    # over the others, its surface a bordered card with a large shadow, and
    # the dashed empty box beneath them. The stack's depth, the drag's pose
    # and the motion are the item's stylesheet.
    class Style < Poetry::Core::Style
      base "relative isolate rounded-lg outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50"

      element :cards, "relative z-10 size-full"
      element :card, "absolute inset-0 touch-pan-y select-none"
      element :item, "flex h-full w-full select-none items-center justify-center rounded-lg border bg-card " \
                     "text-card-foreground shadow-lg"
      element :empty, "absolute inset-0 flex items-center justify-center rounded-lg border border-dashed " \
                      "text-muted-foreground"
      element :empty_text, "text-sm"
    end
  end
end
