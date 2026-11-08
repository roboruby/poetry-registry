# frozen_string_literal: true

module Community
  module MagicuiTypingAnimation
    # Style dictionary for the typed text: the original's tall line and
    # slightly tight tracking, and a cursor that blinks on a step curve.
    class Style < Poetry::Core::Style
      base "leading-20 tracking-[-0.02em]"

      element :cursor, "inline-block"
      element :blink, "animate-[community-magicui-typing-animation-blink_1.2s_step-end_infinite] motion-reduce:animate-none"
    end
  end
end
