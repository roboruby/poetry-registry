# frozen_string_literal: true

module Community
  module MagicuiPulsatingButton
    # Style dictionary for the button: the primary face, and a decorative
    # layer over it that inherits the face's background and carries the
    # ring as a box-shadow keyframe from the item's stylesheet. Both
    # variants hold still under reduced motion.
    class Style < Poetry::Core::Style
      base "relative flex cursor-pointer items-center justify-center rounded-lg bg-primary px-4 py-2 text-center text-primary-foreground " \
           "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ring disabled:pointer-events-none disabled:opacity-50"

      element :label, "relative z-10"
      element :ring, "pointer-events-none absolute inset-0 rounded-[inherit] bg-inherit motion-reduce:animate-none"
      element :ring_pulse, "animate-[community-magicui-pulsating-button-pulse_var(--duration)_ease-out_infinite]"
      element :ring_ripple, "animate-[community-magicui-pulsating-button-ripple_var(--duration)_cubic-bezier(0.16,1,0.3,1)_infinite]"
    end
  end
end
