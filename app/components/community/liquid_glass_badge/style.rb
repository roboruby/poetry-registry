# frozen_string_literal: true

module Community
  module LiquidGlassBadge
    # Style dictionary for the glass badge: a pill 64 by 22 px in the
    # theme's primary colour, in 12 px semibold type. A bg-* and a text-*
    # class colour it, a w-* class widens it for a longer word, and a
    # position class places it on a corner. The canvas, the edge fade of
    # the marquee and which of the two looks shows under reduced motion are
    # in the item's stylesheet; the marquee's keyframes and what gives way
    # once the glass draws are in liquid-glass-liquid-glass's.
    class Style < Poetry::Core::Style
      base "pointer-events-none inline-flex h-[22px] w-16 items-center overflow-visible rounded-full " \
           "bg-primary text-primary-foreground text-xs leading-none font-semibold tracking-[-0.01em]"

      element :canvas, ""
      element :text, "sr-only"
      # The look before the glass draws, and without WebGL2: the word four times over, moving left.
      element :flow, "flex w-full overflow-hidden rounded-full"
      element :marquee, "flex w-max shrink-0 items-center"
      element :copy, "flex items-center"
      element :word, "px-1"
      element :dot, "size-1"
      # The separator in the text's colour, unless dot_class: gives it another.
      element :dot_fill, "bg-current"
      # Under reduced motion: the word once, still and centred.
      element :still, "w-full text-center"
    end
  end
end
