# frozen_string_literal: true

module Community
  module CultUiIllustrationGlobeVercel
    # Style dictionary for the globe: a column that centres the SVG (as wide
    # as its box up to 800 px, its lower half drawn below it), the badge
    # pinned near the globe's base in the background colour with a border,
    # the status word in the theme's mono face, and the replay button
    # behind a border of its own. The badge's shadow, the failed look and
    # the arcs hidden on failure live in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "relative flex w-full flex-col items-center justify-center"

      element :svg, "h-auto w-full max-w-[800px] overflow-visible"
      element :status, "absolute bottom-[6%] left-1/2 flex -translate-x-1/2 select-none items-center overflow-hidden " \
                       "rounded-lg border bg-background"
      element :word, "font-mono text-xs tracking-[0.02em] text-muted-foreground"
      element :replay, "flex cursor-pointer items-center border-l px-3 py-2 text-muted-foreground outline-none " \
                       "transition-colors duration-150 hover:bg-muted focus-visible:ring-[3px] " \
                       "focus-visible:ring-ring/50 focus-visible:ring-inset"
    end
  end
end
