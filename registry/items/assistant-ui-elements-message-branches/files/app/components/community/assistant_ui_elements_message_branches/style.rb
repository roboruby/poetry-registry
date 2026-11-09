# frozen_string_literal: true

module Community
  module AssistantUiElementsMessageBranches
    # The original's column, response and nav classes.
    class Style < Poetry::Core::Style
      base "flex w-full max-w-sm flex-col gap-2"

      element :variant, "community-assistant-ui-elements-message-branches-variant text-foreground/90 min-h-[4.25rem] text-sm leading-relaxed"
      element :nav, "flex items-center gap-1"
    end
  end
end
