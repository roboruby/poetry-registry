# frozen_string_literal: true

module Community
  module AssistantUiElementsConversationMap
    # Style dictionary: the rail, each tick's box (the hover card's root and
    # anchor), the tick button and its bar in three tiers, and the card.
    class Style < Poetry::Core::Style
      base "group/rail flex h-full w-6 flex-col justify-center"

      # The cap keeps a short thread packed instead of spread over the gutter.
      element :tick_box, "flex max-h-3.5 min-h-0 flex-1"
      element :anchor, "flex min-h-0 flex-1"
      element :tick, "group flex min-h-0 flex-1 items-center outline-none"
      element :bar, "w-3 rounded-full transition-[width,height,background-color] duration-200 " \
                    "ease-[cubic-bezier(0.23,1,0.32,1)] motion-reduce:transition-none"
      element :bar_active, "h-[3px] bg-foreground/90 group-focus-within/rail:w-6 group-hover/rail:w-6"
      element :bar_idle, "h-0.5 group-hover:bg-foreground/70 group-focus-visible:bg-foreground/70 " \
                         "group-hover:w-6! group-focus-visible:w-6!"
      element :bar_in_view, "bg-foreground/50 group-focus-within/rail:w-[18px] group-hover/rail:w-[18px]"
      element :bar_rest, "bg-foreground/15"
      element :card, "#{Community::AssistantUiElementsSurfacesHelper::FLOATING} z-50 w-60! rounded-2xl! p-3.5! " \
                     "text-foreground shadow-none outline-none"
      element :title, "line-clamp-2 text-[13px] leading-snug font-medium"
      element :preview, "mt-1 line-clamp-3 text-[13px] leading-relaxed text-muted-foreground"
    end
  end
end
