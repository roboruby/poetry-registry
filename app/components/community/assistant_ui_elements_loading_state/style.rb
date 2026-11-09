# frozen_string_literal: true

module Community
  module AssistantUiElementsLoadingState
    # The original's classes.
    class Style < Poetry::Core::Style
      base "flex flex-col items-center gap-4"

      element :grid, "grid grid-cols-3 gap-1"
      element :cell, "bg-foreground size-2"
      element :label, "text-muted-foreground relative inline-block text-sm"
    end
  end
end
