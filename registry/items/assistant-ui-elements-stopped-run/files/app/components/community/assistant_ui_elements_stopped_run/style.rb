# frozen_string_literal: true

module Community
  module AssistantUiElementsStoppedRun
    # The original's classes.
    class Style < Poetry::Core::Style
      base "flex w-full max-w-sm flex-col gap-3"

      element :text, "text-foreground/80 text-[13.5px] leading-relaxed"
      element :caret, "bg-foreground/20 ms-1 inline-block h-[1em] w-[2px] translate-y-[0.15em] rounded-full"
      element :actions, "flex items-center gap-2"
      element :reason, "text-muted-foreground inline-flex items-center gap-1.5 rounded-full px-2.5 py-1"
      element :square, "size-2.5 shrink-0 fill-current"
      element :continue_form, "ms-auto flex"
      element :continue, "text-foreground/70 hover:bg-foreground/[0.06] hover:text-foreground/95 flex h-7 items-center gap-1 rounded-full px-2.5 text-xs font-medium transition-[background-color,color,scale] duration-150 active:scale-[0.96]"
      element :continue_alone, "ms-auto"
      element :arrow, "size-3 shrink-0"
      element :discard_form, "flex"
      element :discard, "text-muted-foreground hover:bg-foreground/[0.06] hover:text-foreground/90 flex h-7 items-center rounded-full px-2.5 text-xs font-medium transition-[background-color,color,scale] duration-150 active:scale-[0.96]"
    end
  end
end
