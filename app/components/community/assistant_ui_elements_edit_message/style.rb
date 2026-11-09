# frozen_string_literal: true

module Community
  module AssistantUiElementsEditMessage
    # The original's classes over the shared surfaces. amber-700 becomes the
    # theme's warning token.
    class Style < Poetry::Core::Style
      S = Community::AssistantUiElementsSurfacesHelper
      HIDDEN = "[&[hidden]]:hidden"

      base "w-full max-w-sm"

      element :bubble_row, "flex justify-end #{HIDDEN}"
      element :bubble, "#{S::FIELD} hover:bg-foreground/[0.07] max-w-[85%] rounded-2xl px-3.5 py-2.5 text-start " \
                       "text-[13.5px] transition-colors"
      element :editor, "#{S::PAPER} flex w-full flex-col gap-3 rounded-[20px] p-3.5 #{HIDDEN}"
      element :input, "#{S::FIELD} text-foreground/90 focus-visible:ring-foreground/20 resize-none rounded-xl px-3 py-2.5 " \
                      "text-[13.5px] leading-relaxed outline-none focus-visible:ring-1"
      element :warning, "flex items-center gap-2 text-warning"
      element :warning_icon, "size-3.5 shrink-0"
      element :warning_text, "#{S::MONO} tabular-nums"
      element :actions, "flex items-center justify-end gap-2"
      element :cancel, "text-muted-foreground hover:bg-foreground/[0.06] hover:text-foreground/90 h-8 rounded-full px-3.5 " \
                       "text-xs font-medium transition-[background-color,color,scale] duration-150 active:scale-[0.96] " \
                       "motion-reduce:transition-none"
      element :send, "#{S::INK_BUTTON} flex h-8 items-center rounded-full px-3.5 text-xs font-medium " \
                     "disabled:pointer-events-none disabled:opacity-40"
    end
  end
end
