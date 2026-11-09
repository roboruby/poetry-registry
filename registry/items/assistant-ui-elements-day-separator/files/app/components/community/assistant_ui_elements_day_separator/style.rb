# frozen_string_literal: true

module Community
  module AssistantUiElementsDaySeparator
    # The original's thread, day rule, bubble and time classes.
    class Style < Poetry::Core::Style
      base "flex w-full max-w-sm flex-col gap-2"

      element :group, "flex flex-col gap-2"
      element :day, "flex items-center gap-2.5 py-1"
      element :line, "bg-foreground/[0.08] h-px flex-1"
      element :row, "group flex items-baseline gap-2"
      element :text, "max-w-[80%] text-[13.5px] leading-relaxed break-words"
      element :bubble, "bg-foreground/[0.05] rounded-2xl px-3.5 py-2"
      element :plain, "text-foreground/75"
      element :time, "text-foreground/0 group-hover:text-foreground/30 shrink-0 tabular-nums transition-colors"
    end
  end
end
