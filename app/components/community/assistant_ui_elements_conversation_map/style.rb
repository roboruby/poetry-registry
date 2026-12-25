# frozen_string_literal: true

module Community
  module AssistantUiElementsConversationMap
    # Style dictionary: the rail, the hover card's root and its trigger (the
    # stack of ticks), the tick button and its bar in three tiers, and the
    # card.
    class Style < Poetry::Core::Style
      base "group/rail flex h-full w-6 flex-col justify-center"

      # The root and the stack hug the ticks. A tick is 14px tall, which keeps
      # a short thread packed instead of spread over the gutter; a thread too
      # long for the rail shrinks every tick alike. The root stays in the
      # flow whatever is written on it: a rail copied while its card is open
      # has no panel of its own (the open one is portaled out of it), and
      # the popper then places the root instead, the ticks with it.
      element :card_root, "static! flex min-h-0 flex-col"
      element :stack, "flex min-h-0 flex-col"
      element :tick, "group flex h-3.5 min-h-0 items-center outline-none"
      element :bar, "w-3 rounded-full transition-[width,height,background-color] duration-200 " \
                    "ease-[cubic-bezier(0.23,1,0.32,1)] motion-reduce:transition-none"
      element :bar_active, "h-[3px] bg-foreground/90 group-focus-within/rail:w-6 group-hover/rail:w-6"
      element :bar_idle, "h-0.5 group-hover:bg-foreground/70 group-focus-visible:bg-foreground/70 " \
                         "group-hover:w-6! group-focus-visible:w-6!"
      element :bar_in_view, "bg-foreground/50 group-focus-within/rail:w-[18px] group-hover/rail:w-[18px]"
      element :bar_rest, "bg-foreground/15"
      # The card enters and leaves as the original's does: opacity and a 0.97
      # scale over 200 ms, in place of the theme's hover-card animation. The
      # transition names its properties, so the place the popper writes is
      # never eased: the card hops from tick to tick.
      element :card, "#{Community::AssistantUiElementsSurfacesHelper::FLOATING} z-50 w-60! rounded-2xl! p-3.5! " \
                     "text-foreground shadow-none outline-none animate-none! transition-[opacity,scale] " \
                     "duration-200 ease-[cubic-bezier(0.23,1,0.32,1)] motion-reduce:transition-none " \
                     "motion-reduce:duration-0 data-starting-style:scale-[0.97] data-starting-style:opacity-0 " \
                     "data-ending-style:scale-[0.97] data-ending-style:opacity-0"
      element :title, "line-clamp-2 text-[13px] leading-snug font-medium"
      element :preview, "mt-1 line-clamp-3 text-[13px] leading-relaxed text-muted-foreground empty:hidden"
    end
  end
end
