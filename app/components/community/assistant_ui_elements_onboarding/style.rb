# frozen_string_literal: true

module Community
  module AssistantUiElementsOnboarding
    # The original's card, step, dot and button classes.
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} flex w-full max-w-sm flex-col gap-4 rounded-[20px] p-5"

      element :step, "community-assistant-ui-elements-onboarding-step flex flex-col gap-2"
      element :counter, "text-muted-foreground tabular-nums"
      element :title, "text-[15px] font-medium tracking-tight"
      element :body, "text-muted-foreground text-[13px] leading-relaxed break-words"
      element :example, "text-foreground/60 rounded-xl px-3 py-2 text-[13px] leading-relaxed"
      element :footer, "flex items-center gap-2"
      element :dots, "flex gap-1.5"
      element :dot, "h-1 rounded-full transition-all duration-300 motion-reduce:transition-none"
      element :dot_current, "bg-foreground/60 w-4"
      element :dot_other, "bg-foreground/15 w-1"
      element :skip_form, "ms-auto"
      element :skip, "text-muted-foreground hover:bg-foreground/[0.06] hover:text-foreground/90 h-8 rounded-full px-3 text-xs font-medium transition-[background-color,color,scale] duration-150 active:scale-[0.96]"
      element :next, "flex h-8 items-center rounded-full px-3.5 text-xs font-medium"
    end
  end
end
