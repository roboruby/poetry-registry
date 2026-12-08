# frozen_string_literal: true

module Community
  module MotionPrimitivesInView
    # Style dictionary: the transition, and the hidden look each effect
    # eases from while data-hidden is set. With variants the engine writes
    # the motion, so no transition runs.
    class Style < Poetry::Core::Style
      base "transition-[opacity,translate,scale,filter] duration-(--motion-primitives-in-view-duration) ease-out " \
           "motion-reduce:transition-none data-[effect=variants]:transition-none data-hidden:opacity-0 " \
           "data-[effect=slide-up]:data-hidden:translate-y-6 data-[effect=slide-down]:data-hidden:-translate-y-6 " \
           "data-[effect=scale]:data-hidden:scale-90 data-[effect=blur]:data-hidden:blur-md"
    end
  end
end
