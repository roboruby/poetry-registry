# frozen_string_literal: true

module Community
  module MotionPrimitivesTextShimmer
    # Style dictionary: transparent text over a two-layer background (the
    # sweeping band over the muted base), clipped to the glyphs.
    class Style < Poetry::Core::Style
      base [
        "relative inline-block bg-[length:250%_100%,auto] bg-clip-text text-transparent",
        "[background-repeat:no-repeat,padding-box]",
        "[--base-color:var(--muted-foreground)] [--base-gradient-color:var(--foreground)]",
        "animate-[community-motion-primitives-text-shimmer-sweep_var(--shimmer-duration)_linear_infinite] motion-reduce:animate-none"
      ].join(" ")
    end
  end
end
