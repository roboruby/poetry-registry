# frozen_string_literal: true

module Community
  module MotionPrimitivesImageComparison
    # Style dictionary: a clipped, unselectable frame (16:10 unless the
    # caller sizes it), both images covering it and clipped at
    # --image-comparison-position (the clip and left rules live in the
    # item's css), and a thin full-height slider whose left edge sits there.
    class Style < Poetry::Core::Style
      base "relative aspect-[16/10] w-full min-w-0 touch-pan-y select-none overflow-hidden data-[hover]:cursor-ew-resize"

      element :left, "absolute inset-0 h-full w-full object-cover community-motion-primitives-image-comparison-left"
      element :right, "absolute inset-0 h-full w-full object-cover community-motion-primitives-image-comparison-right"
      element :slider, "absolute top-0 bottom-0 w-1 cursor-ew-resize bg-background outline-none focus-visible:ring-2 " \
                       "focus-visible:ring-ring community-motion-primitives-image-comparison-slider"
    end
  end
end
