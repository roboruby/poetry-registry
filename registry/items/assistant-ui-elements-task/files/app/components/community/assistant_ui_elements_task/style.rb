# frozen_string_literal: true

module Community
  module AssistantUiElementsTask
    # Style dictionary for the task clock: quiet tabular figures.
    class Style < Poetry::Core::Style
      base "text-xs tabular-nums text-muted-foreground"
    end
  end
end
