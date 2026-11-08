# frozen_string_literal: true

module Community
  module MagicuiRipple
    # Style dictionary: a masked layer over its container, and rings
    # centred with translate classes while a keyframe pulses `scale`.
    class Style < Poetry::Core::Style
      base "pointer-events-none absolute inset-0 select-none mask-[linear-gradient(to_bottom,white,transparent)]"

      element :ring, "absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 rounded-full border border-foreground bg-foreground/25 shadow-xl animate-[community-magicui-ripple-pulse_var(--duration,2s)_ease_infinite] motion-reduce:animate-none"
    end
  end
end
