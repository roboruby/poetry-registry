# frozen_string_literal: true

module Community
  module AssistantUiElementsMemoryChips
    # The original's root, header and chip row classes.
    class Style < Poetry::Core::Style
      base "flex w-full max-w-sm flex-col gap-2"

      element :header, "flex items-center gap-1.5"
      element :icon, "text-muted-foreground size-3.5 shrink-0"
      element :list, "flex flex-wrap gap-1.5"
      element :forget_icon, "size-2.5 shrink-0"
    end
  end
end
