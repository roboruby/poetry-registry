# frozen_string_literal: true

module Community
  module MagicuiBlurFade
    # Style dictionary for the blur fade: the two keyframes (fade with
    # offset after the delay, blur at once) timed by the root's custom
    # properties, none under reduced motion, and the hidden look with no
    # animation while the in_view controller holds it. Each class stays one
    # literal, so Tailwind's scan finds it whole.
    class Style < Poetry::Core::Style
      ANIMATION = "animate-[community-magicui-blur-fade-in_var(--magicui-blur-fade-duration)_ease-out_var(--magicui-blur-fade-delay)_backwards,community-magicui-blur-fade-unblur_var(--magicui-blur-fade-duration)_ease-out]" # rubocop:disable Layout/LineLength

      base "#{ANIMATION} motion-reduce:animate-none " \
           "data-hidden:animate-none data-hidden:opacity-0 data-hidden:translate-x-(--magicui-blur-fade-x) " \
           "data-hidden:translate-y-(--magicui-blur-fade-y) data-hidden:blur-(--magicui-blur-fade-blur)"
    end
  end
end
