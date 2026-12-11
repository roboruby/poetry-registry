# frozen_string_literal: true

module Community
  module CultUiHaloSegmented
    # Style dictionary for the halo segmented control. The frame, the rim's
    # shape, the track and the segments are classes here; the rim's colours
    # and travel, the fill, the shadow values, the thumb's look and its
    # spring are in the item's stylesheet, which reads the root's state.
    class Style < Poetry::Core::Style
      base "relative inline-flex max-w-full rounded-full p-px"

      # The rim: two blurred blobs in the frame's lower half, clipped to its
      # pill. Colour, place and travel come from the stylesheet.
      element :rim, "pointer-events-none absolute inset-0 overflow-hidden rounded-full"
      element :glow, "absolute inset-x-0 bottom-0 h-1/2"
      element :blob_primary, "absolute -bottom-4 h-14 w-44 blur-xl"
      element :blob_secondary, "absolute -bottom-3 h-11 w-36 blur-lg"

      # The track over the rim: its fill is the stylesheet's.
      element :surface, "relative rounded-full border border-border/90 shadow-(--cult-ui-halo-segmented-shadow) " \
                        "dark:border-border"
      element :surface_translucent, "backdrop-blur-xl backdrop-saturate-150"
      element :track, "relative p-1"

      # The thumb sits in the track's padding, as tall as a segment; the
      # controller writes its offset and width.
      element :thumb, "pointer-events-none absolute top-1 right-auto bottom-1 left-0 rounded-full"

      # Poetry's toggle group over the thumb, and its items as equal
      # segments. Plain utilities here outrank the theme's toggle rules
      # (hover and pressed fills, the segmented chain's corners), which sit
      # in the base layer.
      element :group, "relative z-1 flex w-full min-w-0 gap-0"
      element :item, "relative flex h-auto min-h-9 min-w-0 flex-1 items-center justify-center rounded-full " \
                     "bg-transparent px-4 py-2 font-medium text-muted-foreground text-sm tracking-tight antialiased " \
                     "outline-none transition-colors duration-200 ease-out focus-visible:ring-2 " \
                     "focus-visible:ring-ring/35 focus-visible:ring-offset-2 focus-visible:ring-offset-background " \
                     "disabled:pointer-events-none disabled:opacity-50 data-pressed:text-foreground"
    end
  end
end
