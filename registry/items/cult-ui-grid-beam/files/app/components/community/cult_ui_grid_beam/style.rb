# frozen_string_literal: true

module Community
  module CultUiGridBeam
    # Style dictionary for the grid: a positioned root that clips to its
    # corners, the decorative layer over all of it (clipped to the same
    # corners), the dividers stretched over the box in the theme's border
    # colour, the canvas over them, and the content lifted above.
    class Style < Poetry::Core::Style
      base "relative overflow-hidden"

      element :layer, "pointer-events-none absolute inset-0 overflow-hidden rounded-[inherit]"
      element :dividers, "absolute inset-0 size-full stroke-border"
      element :canvas, "absolute inset-0 block size-full rounded-[inherit]"
      element :content, "relative"
    end
  end
end
