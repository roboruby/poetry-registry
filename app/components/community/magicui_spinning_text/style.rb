# frozen_string_literal: true

module Community
  module MagicuiSpinningText
    # Style dictionary: a relative ring that turns, and letters that sit at
    # its centre and are rotated out to their place on the circle.
    class Style < Poetry::Core::Style
      base "relative animate-[community-magicui-spinning-text-turn_var(--spin-duration)_linear_infinite] motion-reduce:animate-none"

      element :letter, "absolute top-1/2 left-1/2 inline-block origin-center [transform:translate(-50%,-50%)_rotate(calc(360deg/var(--total)*var(--index)))_translateY(calc(var(--radius,5)*-1ch))]"
    end
  end
end
