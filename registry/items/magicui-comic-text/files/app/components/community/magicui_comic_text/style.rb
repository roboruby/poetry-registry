# frozen_string_literal: true

module Community
  module MagicuiComicText
    # Style dictionary: skewed uppercase heavy lettering, dot-filled through
    # a text clip, entering with an overshoot that stops under reduced motion.
    class Style < Poetry::Core::Style
      base "select-none text-center uppercase -skew-x-10 bg-size-[8px_8px] bg-clip-text text-transparent animate-[community-magicui-comic-text-pop_0.6s_cubic-bezier(0.175,0.885,0.32,1.275)_both] motion-reduce:animate-none"
    end
  end
end
