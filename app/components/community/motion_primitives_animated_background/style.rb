# frozen_string_literal: true

module Community
  module MotionPrimitivesAnimatedBackground
    # Style dictionary for the animated background: the caller lays the
    # items out on the group, each item is a relative inline-flex, and the
    # background fills it behind the content.
    class Style < Poetry::Core::Style
      base "contents"

      element :item, "relative inline-flex"
      element :background, "absolute inset-0 " \
                           "motion-safe:data-[entering]:animate-[community-motion-primitives-animated-background-in_var(--community-motion-primitives-animated-background-fade)_ease-out_both] " \
                           "motion-safe:data-[leaving]:animate-[community-motion-primitives-animated-background-out_var(--community-motion-primitives-animated-background-fade)_ease-out_both]"
      element :content, "z-10"
    end
  end
end
