# frozen_string_literal: true

module Community
  module AssistantUiElementsTypingIndicator
    # The original's pill, status row and dot classes.
    class Style < Poetry::Core::Style
      base ""

      element :bubble, "w-fit rounded-full px-4 py-3.5"
      element :dots, "flex gap-1"
      element :dot, "community-assistant-ui-elements-typing-indicator-dot bg-foreground/40 size-1.5 rounded-full"
    end
  end
end
