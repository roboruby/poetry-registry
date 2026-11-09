# frozen_string_literal: true

module Community
  module AssistantUiElementsConversationSearch
    # Style dictionary: the root, the pill, its field, count and step
    # buttons, the snippet, the match and the rail with its ticks.
    class Style < Poetry::Core::Style
      surfaces = Community::AssistantUiElementsSurfacesHelper

      base "flex w-full min-w-0 max-w-sm gap-2"

      element :column, "flex min-w-0 flex-1 flex-col gap-2"
      element :pill, "#{surfaces::PAPER} flex items-center gap-2 rounded-full py-1.5 pr-1.5 pl-3"
      element :icon, "size-3.5 shrink-0 text-muted-foreground"
      element :input, "min-w-0 flex-1 bg-transparent text-[13px] text-foreground/85 outline-none placeholder:text-muted-foreground"
      element :count, "#{surfaces::MONO} shrink-0 text-muted-foreground tabular-nums"
      element :step, "#{surfaces::GHOST_BUTTON} size-6 shrink-0"
      element :snippet, "#{surfaces::FIELD} hidden rounded-xl px-3 py-2 text-xs leading-relaxed " \
                        "data-[active=true]:block " \
                        "data-[active=true]:animate-[community-assistant-ui-elements-conversation-search-fade_200ms_ease-out]"
      element :muted, "text-muted-foreground"
      element :match, "rounded bg-warning/35 px-0.5 text-foreground/95"
      element :rail, "relative w-1.5 shrink-0 rounded-full bg-foreground/[0.04] inset-ring inset-ring-border forced-colors:border"
      element :tick, "absolute inset-x-0 h-1 rounded-full bg-warning/35 transition-colors duration-200 " \
                     "forced-color-adjust-none forced-colors:bg-[CanvasText] motion-reduce:transition-none " \
                     "data-[active=true]:bg-warning data-[active=true]:forced-colors:bg-[Highlight]"
    end
  end
end
