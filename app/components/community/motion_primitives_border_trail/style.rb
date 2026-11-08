# frozen_string_literal: true

module Community
  module MotionPrimitivesBorderTrail
    # Style dictionary: the masked border ring and the traveling block.
    class Style < Poetry::Core::Style
      base "pointer-events-none absolute inset-0 rounded-[inherit] border border-transparent mask-[linear-gradient(transparent,transparent),linear-gradient(#000,#000)] mask-intersect [mask-clip:padding-box,border-box]"

      element :dot, "community-motion-primitives-border-trail-dot absolute aspect-square bg-(--trail-color)"
    end
  end
end
