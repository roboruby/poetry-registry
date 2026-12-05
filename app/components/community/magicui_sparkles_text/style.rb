# frozen_string_literal: true

module Community
  module MagicuiSparklesText
    # Style dictionary: bold display text with stars positioned over it.
    class Style < Poetry::Core::Style
      base "text-6xl font-bold"

      element :wrap, "relative inline-block"
      element :star, "pointer-events-none absolute z-20 opacity-0 animate-[community-magicui-sparkles-text-twinkle_0.8s_linear_infinite_backwards] " \
                     "motion-reduce:animate-none motion-reduce:scale-(--sparkle-scale) motion-reduce:rotate-[120deg] motion-reduce:opacity-100"
    end
  end
end
