# frozen_string_literal: true

module Community
  module MagicuiComicText
    # Style dictionary: upright uppercase heavy lettering, dot-filled through
    # a text clip, entering with an overshoot that stops under reduced motion.
    # No slant: the original's skewX(-10deg) is overwritten by its entrance
    # animation's transform, so its page draws the words upright.
    class Style < Poetry::Core::Style
      base "select-none text-center uppercase bg-size-[8px_8px] bg-clip-text text-transparent animate-[community-magicui-comic-text-pop_0.6s_cubic-bezier(0.175,0.885,0.32,1.275)_both] motion-reduce:animate-none"
    end
  end
end
