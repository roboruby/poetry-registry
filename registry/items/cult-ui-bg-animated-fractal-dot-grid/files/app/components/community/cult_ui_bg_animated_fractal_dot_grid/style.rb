# frozen_string_literal: true

module Community
  module CultUiBgAnimatedFractalDotGrid
    # Style dictionary for the grid: a positioned root, the decorative layer
    # over all of it (clipped to the root's corners), the canvas on the
    # theme's muted surface multiplied into what lies under it (screened in
    # the dark scheme, where a multiply would black the dots out), the
    # grain overlaid, the pointer's two glow circles centred on the pointer,
    # and the content lifted above. The fade, the glow's place and its
    # gradients live in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "relative"

      element :layer, "pointer-events-none absolute inset-0 overflow-hidden rounded-[inherit]"
      element :canvas, "absolute inset-0 block size-full bg-muted mix-blend-multiply dark:mix-blend-screen"
      element :noise, "absolute inset-0 size-full mix-blend-overlay"
      element :glow, "absolute inset-0"
      element :halo, "absolute size-40 -translate-x-1/2 -translate-y-1/2 rounded-full blur-[10px]"
      element :spot, "absolute size-20 -translate-x-1/2 -translate-y-1/2 rounded-full"
      element :content, "relative"
    end
  end
end
