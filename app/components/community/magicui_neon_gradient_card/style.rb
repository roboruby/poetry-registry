# frozen_string_literal: true

module Community
  module MagicuiNeonGradientCard
    # Style dictionary: the root sets the stacking context and the query
    # container; the content is the card face over the neon ring and glow.
    class Style < Poetry::Core::Style
      base "community-magicui-neon-gradient-card relative z-10 size-full rounded-(--border-radius)"

      element :content, "community-magicui-neon-gradient-card-content relative size-full min-h-[inherit] rounded-(--card-content-radius) bg-muted p-6 wrap-break-word"
    end
  end
end
