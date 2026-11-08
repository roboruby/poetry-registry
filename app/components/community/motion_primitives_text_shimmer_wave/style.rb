# frozen_string_literal: true

module Community
  module MotionPrimitivesTextShimmerWave
    # Style dictionary: a muted inline block with perspective, and letters
    # that keep their 3D space and their spaces. The wave itself (offset,
    # scale, turn, colour from a progress number) is in this item's
    # stylesheet, keyed on the letter's data-slot.
    class Style < Poetry::Core::Style
      base "relative inline-block text-muted-foreground [perspective:500px] [--tsw-base:var(--color-muted-foreground)] [--tsw-peak:var(--color-foreground)]"

      element :char, "inline-block whitespace-pre [transform-style:preserve-3d] motion-reduce:animate-none"
    end
  end
end
