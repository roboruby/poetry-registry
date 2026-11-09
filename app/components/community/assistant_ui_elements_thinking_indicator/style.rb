# frozen_string_literal: true

module Community
  module AssistantUiElementsThinkingIndicator
    # The original's line, dot, label and time classes.
    class Style < Poetry::Core::Style
      base "text-muted-foreground flex items-center gap-2.5 text-sm"

      element :dot, "size-1.5 shrink-0 animate-pulse rounded-full bg-chart-2 motion-reduce:animate-none"
      element :entrance, "community-assistant-ui-elements-thinking-indicator-label relative inline-block min-w-0 truncate leading-tight"
      element :elapsed, "text-muted-foreground shrink-0 tabular-nums"
    end
  end
end
