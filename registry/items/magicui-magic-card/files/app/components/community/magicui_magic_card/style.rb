# frozen_string_literal: true

module Community
  module MagicuiMagicCard
    # Style dictionary: a clipped root with a transparent border (its
    # background, in the item's css, paints the gradient into it), the
    # surface inset a pixel, the glow or the orb over it, and the content
    # on top.
    class Style < Poetry::Core::Style
      base "group relative isolate overflow-hidden rounded-xl border border-transparent"

      element :surface, "absolute inset-px z-20 rounded-[inherit] bg-background"
      element :glow, "pointer-events-none absolute inset-px z-30 rounded-[inherit]"
      element :orb, "pointer-events-none absolute top-0 left-0 z-30 rounded-full opacity-0 mix-blend-multiply will-change-[translate,opacity] dark:mix-blend-screen"
      element :content, "relative z-40"
    end
  end
end
