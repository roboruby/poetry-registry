# frozen_string_literal: true

module Community
  module AssistantUiElementsNumberTicker
    # The original's root, number, window, column and cell classes.
    class Style < Poetry::Core::Style
      base "flex flex-col items-center gap-2.5"

      element :number, "flex text-3xl font-medium tracking-tight tabular-nums"
      element :window, "inline-flex h-[1.15em] overflow-hidden"
      element :column, "community-assistant-ui-elements-number-ticker-column flex flex-col"
      element :cell, "h-[1.15em] leading-[1.15]"
      element :char, "h-[1.15em] leading-[1.15]"
      element :label, "text-muted-foreground"
    end
  end
end
