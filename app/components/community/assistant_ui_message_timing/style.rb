# frozen_string_literal: true

module Community
  module AssistantUiMessageTiming
    # Style dictionary: the badge button, the popover bubble (passed to the
    # tooltip, which moves it to body) and the label and value rows.
    class Style < Poetry::Core::Style
      base "contents"

      element :tooltip, "contents"
      element :trigger, "flex items-center rounded-md p-1 font-mono text-xs tabular-nums text-muted-foreground transition-colors hover:bg-accent hover:text-accent-foreground"
      element :popover, "border bg-popover px-3 py-2 text-popover-foreground [&_[data-slot=tooltip-arrow]]:hidden"
      element :grid, "grid min-w-35 gap-1.5 text-xs"
      element :row, "flex items-center justify-between gap-4"
      element :label, "text-muted-foreground"
      element :value, "font-mono tabular-nums"
    end
  end
end
