# frozen_string_literal: true

module Community
  module MagicuiDiaTextReveal
    # Style dictionary: transparent glyphs over the root's gradient, the
    # sweep keyframe timed by the root's custom properties (none under
    # reduced motion; no animation and no paint while the controller holds
    # it), and the single-line box several texts rotate in. Each class
    # stays one literal, so Tailwind's scan finds it whole.
    class Style < Poetry::Core::Style
      ANIMATION = "animate-[community-magicui-dia-text-reveal-sweep_var(--magicui-dia-text-reveal-duration)_cubic-bezier(0.65,0,0.35,1)_var(--magicui-dia-text-reveal-delay)_both]" # rubocop:disable Layout/LineLength

      base "-translate-y-0.5 align-bottom leading-[100%] text-transparent bg-clip-text bg-size-[100%_100%] " \
           "[--magicui-dia-text-reveal-pos:117%] bg-(image:--magicui-dia-text-reveal-gradient) " \
           "#{ANIMATION} motion-reduce:animate-none data-hidden:animate-none data-hidden:bg-none " \
           "data-multi:inline-block data-multi:overflow-hidden data-multi:whitespace-nowrap " \
           "data-multi:transition-[width] data-multi:duration-400 data-multi:ease-[cubic-bezier(0.4,0,0.2,1)]"
    end
  end
end
