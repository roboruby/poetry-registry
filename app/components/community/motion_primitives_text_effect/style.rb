# frozen_string_literal: true

module Community
  module MotionPrimitivesTextEffect
    # Style dictionary: the root fades in over 0.3 s as the original's
    # container does; a piece runs the enter keyframe from its own start
    # time (none under reduced motion). A word, a character and a space
    # are inline blocks that keep their whitespace; a line is a block.
    # Each class stays one literal, so Tailwind's scan finds it whole.
    class Style < Poetry::Core::Style
      ENTER = "animate-[community-motion-primitives-text-effect-enter_var(--motion-primitives-text-effect-duration)_ease-in-out_var(--motion-primitives-text-effect-at)_backwards] motion-reduce:animate-none" # rubocop:disable Layout/LineLength

      base "animate-[community-motion-primitives-text-effect-fade_0.3s_cubic-bezier(0.25,0.1,0.35,1)] motion-reduce:animate-none"

      element :segment, "inline-block whitespace-pre #{ENTER}"
      element :line, "block #{ENTER}"
      element :word, "inline-block whitespace-pre"
    end
  end
end
