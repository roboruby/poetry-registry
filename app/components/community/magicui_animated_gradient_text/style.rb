# frozen_string_literal: true

module Community
  module MagicuiAnimatedGradientText
    # Style dictionary: a clipped, transparent-text gradient three times
    # the width of the text that slides along it.
    class Style < Poetry::Core::Style
      base "inline bg-linear-to-r from-(--color-from) via-(--color-to) to-(--color-from) bg-size-[var(--bg-size)_100%] bg-clip-text text-transparent animate-[community-magicui-animated-gradient-text-slide_8s_linear_infinite] motion-reduce:animate-none"
    end
  end
end
