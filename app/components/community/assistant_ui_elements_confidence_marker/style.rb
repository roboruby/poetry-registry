# frozen_string_literal: true

module Community
  module AssistantUiElementsConfidenceMarker
    # The original's paragraph, claim, row, pill and dot classes.
    class Style < Poetry::Core::Style
      base "flex w-full min-w-0 max-w-sm flex-col gap-2.5"

      element :paragraph, "text-[13.5px] leading-relaxed"
      element :claim, "inline cursor-help rounded text-start underline decoration-2 underline-offset-[3px] transition-colors outline-none focus-visible:ring-1 focus-visible:ring-foreground/20"
      element :row, "flex h-9 items-start"
      element :pill, "community-assistant-ui-elements-confidence-marker-in text-muted-foreground flex items-center gap-1.5 rounded-full px-2.5 py-1.5"
      element :dot, "size-1.5 rounded-full bg-warning " \
                    "group-data-[confidence=grounded]:bg-success group-data-[confidence=uncertain]:bg-destructive"
    end
  end
end
