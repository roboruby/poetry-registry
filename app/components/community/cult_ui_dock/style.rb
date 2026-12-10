# frozen_string_literal: true

module Community
  module CultUiDock
    # Style dictionary for the dock: a wrapper at the bottom centre of its
    # container, a 56px bar on the muted surface with its cards along the
    # bottom, square cards (their width, the open state and the bounce live
    # in the item's stylesheet), the face clipped round its image and glow,
    # the dot under an open card, and the divider's thin rule.
    class Style < Poetry::Core::Style
      base "absolute bottom-4 left-1/2 w-max -translate-x-1/2"

      element :bar, "h-14 gap-3 rounded-xl border-0 bg-muted/50 p-2 transition-colors " \
                    "hover:bg-muted dark:hover:bg-muted/80"
      element :item, "flex shrink-0 flex-col items-center gap-1"
      element :card, "aspect-square shrink-0 rounded-lg border border-foreground/5 bg-muted brightness-90 saturate-90 " \
                     "outline-none hover:brightness-112 hover:saturate-100 focus-visible:ring-[3px] " \
                     "focus-visible:ring-ring/50 active:scale-95"
      element :inner, "relative z-0 flex size-full items-center justify-center overflow-hidden rounded-md"
      element :glow, "absolute z-10 translate-y-2.5 scale-125 opacity-40 blur-md"
      element :image, "relative z-0 size-1/2 rounded-full border border-foreground/30 dark:border-foreground/10"
      element :open, "relative z-0 size-full items-center justify-center rounded-full"
      element :dot, "size-1.5 rounded-full bg-foreground opacity-50"
      element :divider, "flex h-full cursor-ns-resize touch-pan-x items-center p-1.5 select-none"
      element :rule, "h-full w-0.5 rounded bg-foreground/10"
    end
  end
end
