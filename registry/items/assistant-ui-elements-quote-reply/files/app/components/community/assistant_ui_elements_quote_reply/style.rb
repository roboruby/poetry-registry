# frozen_string_literal: true

module Community
  module AssistantUiElementsQuoteReply
    # The original's classes, verbatim; the selection tint is the theme's chart-2.
    class Style < Poetry::Core::Style
      base "flex w-full max-w-sm flex-col gap-2.5"

      element :text, "relative text-[13.5px] leading-relaxed"
      element :context, "text-foreground/70"
      element :selection, "text-foreground/95 rounded bg-chart-2/20 px-0.5"
      element :slot, "flex h-9 items-start"
      element :toolbar, "community-assistant-ui-elements-quote-reply-toolbar flex items-center gap-0.5 rounded-full p-1"
      element :action, "text-foreground/60 hover:bg-foreground/[0.06] hover:text-foreground/90 flex h-7 items-center gap-1.5 rounded-full px-2.5 text-xs font-medium transition-[background-color,color,scale] duration-150 active:scale-[0.96]"
      element :icon, "size-3.5 shrink-0"
      element :quoted, "community-assistant-ui-elements-quote-reply-quoted flex flex-col gap-1"
      element :muted, "text-muted-foreground"
      element :quote_text, "border-foreground/15 text-muted-foreground border-s-2 ps-2.5 text-xs leading-relaxed"
    end
  end
end
