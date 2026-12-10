# frozen_string_literal: true

module Community
  module CultUiAiBlobWarp
    # Style dictionary for the avatar: the original's round frame (size-8,
    # a faint border, the muted fill), the breathing layer that fills it
    # and holds the palette's gradient, and the canvas over that gradient.
    # The breath and the gradient live in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "relative isolate block size-8 overflow-hidden rounded-full border border-border/10 bg-muted"

      element :pulse, "pointer-events-none absolute inset-0 origin-center rounded-full"
      element :canvas, "absolute inset-0 block size-full"
    end
  end
end
