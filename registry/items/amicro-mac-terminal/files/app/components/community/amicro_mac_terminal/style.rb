# frozen_string_literal: true

module Community
  module AmicroMacTerminal
    # Style dictionary for the prompt: the foreground in the monospace
    # font, and a block cursor in the same color that blinks once a second.
    class Style < Poetry::Core::Style
      base "flex items-center font-mono text-sm text-foreground"

      element :cursor, "ml-1.5 inline-block h-4 w-2 bg-current animate-[community-amicro-mac-terminal-blink_1s_linear_infinite] motion-reduce:animate-none"
    end
  end
end
