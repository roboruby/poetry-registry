# frozen_string_literal: true

module Community
  module MagicuiTextAnimate
    # Style dictionary: the root keeps the text's own line breaks; a piece
    # is an inline block (a line, a block) running the fade and the move
    # keyframes from its own start time, none under reduced motion, and
    # hidden without animation while the root waits to come into view.
    # Each class stays one literal, so Tailwind's scan finds it whole.
    class Style < Poetry::Core::Style
      ANIMATION = "animate-[community-magicui-text-animate-fade_var(--magicui-text-animate-fade)_ease-in-out_var(--magicui-text-animate-at)_backwards,community-magicui-text-animate-move_var(--magicui-text-animate-move)_var(--magicui-text-animate-ease)_var(--magicui-text-animate-at)_backwards] motion-reduce:animate-none [[data-hidden]>&]:animate-none [[data-hidden]>&]:opacity-0" # rubocop:disable Layout/LineLength

      base "whitespace-pre-wrap"

      element :segment, "inline-block whitespace-pre #{ANIMATION}"
      element :line, "block #{ANIMATION}"
    end
  end
end
