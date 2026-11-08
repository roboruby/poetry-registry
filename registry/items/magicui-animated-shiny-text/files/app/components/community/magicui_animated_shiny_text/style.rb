# frozen_string_literal: true

module Community
  module MagicuiAnimatedShinyText
    # Style dictionary: muted text under a transparent-to-foreground-to-
    # transparent gradient clipped to the glyphs, panned by a keyframe from
    # this item's stylesheet.
    class Style < Poetry::Core::Style
      base [
        "mx-auto max-w-md text-muted-foreground/70",
        "animate-[community-magicui-animated-shiny-text-shine_8s_infinite] motion-reduce:animate-none",
        "bg-size-[var(--shiny-width)_100%] bg-clip-text bg-position-[0_0] bg-no-repeat",
        "bg-linear-to-r from-transparent via-foreground/80 via-50% to-transparent"
      ].join(" ")
    end
  end
end
