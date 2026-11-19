# frozen_string_literal: true

module Community
  module MotionPrimitivesTextEffect
    # Style dictionary: the root fades in over 0.3 s as the original's
    # container does; a piece runs the enter keyframe from its own start
    # time (none under reduced motion). A word, a character and a space
    # are inline blocks that keep their whitespace; a line is a block.
    # While the root is leaving, a piece runs the exit keyframe from its
    # own leaving time and stays where it ends.
    # Each class stays one literal, so Tailwind's scan finds it whole.
    class Style < Poetry::Core::Style
      LEAVE = "group-data-[state=leaving]/motion-primitives-text-effect:animate-[community-motion-primitives-text-effect-exit_var(--motion-primitives-text-effect-duration)_ease-in-out_var(--motion-primitives-text-effect-out)_forwards] motion-reduce:group-data-[state=leaving]/motion-primitives-text-effect:animate-none" # rubocop:disable Layout/LineLength
      ENTER = "animate-[community-motion-primitives-text-effect-enter_var(--motion-primitives-text-effect-duration)_ease-in-out_var(--motion-primitives-text-effect-at)_backwards] motion-reduce:animate-none" # rubocop:disable Layout/LineLength

      base "group/motion-primitives-text-effect animate-[community-motion-primitives-text-effect-fade_0.3s_cubic-bezier(0.25,0.1,0.35,1)] motion-reduce:animate-none"

      element :segment, "inline-block whitespace-pre #{ENTER} #{LEAVE}"
      element :line, "block #{ENTER} #{LEAVE}"
      element :word, "inline-block whitespace-pre"
    end
  end
end
