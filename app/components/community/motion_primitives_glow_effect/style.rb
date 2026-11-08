# frozen_string_literal: true

module Community
  module MotionPrimitivesGlowEffect
    # Style dictionary: the layer fills its wrapper and scales from its
    # centre; one blur per preset, as in the original. The gradients and
    # their motion live in the item's stylesheet, keyed on data-mode.
    class Style < Poetry::Core::Style
      base "pointer-events-none absolute inset-0 size-full scale-(--glow-scale) transform-gpu will-change-transform [backface-visibility:hidden]"

      variant :blur, {
        softest: "blur-xs",
        soft: "blur-sm",
        medium: "blur-md",
        strong: "blur-lg",
        stronger: "blur-xl",
        strongest: "blur-xl",
        none: "blur-none"
      }
    end
  end
end
