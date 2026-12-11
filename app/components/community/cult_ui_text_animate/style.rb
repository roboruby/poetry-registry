# frozen_string_literal: true

module Community
  module CultUiTextAnimate
    # The heading's classes: the original's spacing and weight in the
    # theme's foreground. The six types that move whole letters make the
    # heading a clipped flex row at text-4xl; the two that group letters
    # by word flow like text at text-3xl. Both reach text-5xl from md up.
    # The keyframes are the item's stylesheet.
    class Style < Poetry::Core::Style
      base "mt-10 px-8 pt-5 pb-8 font-black text-foreground md:text-5xl"

      variant :type, fade_in: "flex overflow-hidden text-4xl",
                     fade_in_up: "flex overflow-hidden text-4xl",
                     pop_in: "flex overflow-hidden text-4xl",
                     shift_in_up: "flex overflow-hidden text-4xl",
                     whip_in_up: "flex overflow-hidden text-4xl",
                     calm_in_up: "flex overflow-hidden text-4xl",
                     roll_in: "text-3xl",
                     whip_in: "text-3xl"

      element :text, "sr-only"
      element :word, "mr-[0.25em] inline-block whitespace-nowrap"
      element :word_letter, "-mr-[0.01em] inline-block"
      element :pop_letter, "scale-110"
    end
  end
end
