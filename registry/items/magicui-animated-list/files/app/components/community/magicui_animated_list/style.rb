# frozen_string_literal: true

module Community
  module MagicuiAnimatedList
    # Style dictionary for the animated list: the original's centered
    # column with a 1rem gap (a variable, so the arrival can take it back),
    # and items that wait for their turn hidden, then grow their row from
    # nothing, scale up from the top and fade in. The keyframe and its
    # spring easing live in this item's stylesheet, which also stops them
    # under reduced motion. Each class stays one literal, so Tailwind's
    # scan finds it whole.
    class Style < Poetry::Core::Style
      ENTER = "animate-[community-magicui-animated-list-enter_500ms_ease-out_var(--magicui-animated-list-delay)_backwards]"

      base "flex flex-col items-center gap-(--magicui-animated-list-gap) " \
           "[--magicui-animated-list-gap:calc(var(--spacing)*4)]"

      element :item, "mx-auto grid w-full origin-top grid-rows-[1fr] last:[--magicui-animated-list-gap:0px] #{ENTER}"
      element :item_content, "min-h-0"
    end
  end
end
