# frozen_string_literal: true

module Community
  module MagicuiOrbitingCircles
    # Style dictionary for the orbit: a root that fills its positioned
    # container and centers on it, the ring in the foreground color at a
    # tenth of its strength, and round travellers that sit at their angle
    # on the ring and loop around it, holding still under reduced motion.
    class Style < Poetry::Core::Style
      base "pointer-events-none absolute inset-0 flex items-center justify-center"

      element :path, "pointer-events-none absolute inset-0 size-full"
      element :ring, "stroke-foreground/10 stroke-1"
      element :item, "pointer-events-auto absolute flex size-(--orbit-icon-size) items-center justify-center " \
                     "rounded-full " \
                     "[transform:rotate(var(--orbit-angle))_translateY(var(--orbit-radius))_rotate(calc(var(--orbit-angle)*-1))] " \
                     "animate-[community-magicui-orbiting-circles-orbit_var(--orbit-duration)_linear_infinite] " \
                     "motion-reduce:animate-none"
      element :item_reverse, "animate-[community-magicui-orbiting-circles-orbit_var(--orbit-duration)_linear_infinite_reverse]"
    end
  end
end
