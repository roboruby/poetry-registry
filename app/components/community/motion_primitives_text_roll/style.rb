# frozen_string_literal: true

module Community
  module MotionPrimitivesTextRoll
    # Style dictionary: each letter is a 3D stage holding two absolutely
    # placed copies and an invisible one that gives it its width. The
    # outgoing copy ends turned away, the incoming one ends flat.
    class Style < Poetry::Core::Style
      base "inline-block"

      element :letter, "relative inline-block [perspective:10000px] [transform-style:preserve-3d]"
      element :out, "absolute inline-block [backface-visibility:hidden] [transform-origin:50%_25%] [transform:rotateX(90deg)] animate-[community-motion-primitives-text-roll-out_var(--tr-dur)_ease-in_var(--tr-out)_both] motion-reduce:animate-none"
      element :incoming, "absolute inline-block [backface-visibility:hidden] [transform-origin:50%_100%] [transform:rotateX(0deg)] animate-[community-motion-primitives-text-roll-in_var(--tr-dur)_ease-in_var(--tr-in)_both] motion-reduce:animate-none"
    end
  end
end
