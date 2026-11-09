# frozen_string_literal: true

module Community
  module AssistantUiElementsRecommendationCard
    # The original's classes over the shared surfaces.
    class Style < Poetry::Core::Style
      S = Community::AssistantUiElementsSurfacesHelper

      base "#{S::PAPER} flex w-full max-w-sm flex-col gap-3 rounded-[20px] p-4"

      element :question, "text-sm font-medium"
      element :body, "text-muted-foreground text-[13px] leading-relaxed"
      element :footer, "flex h-8 items-center justify-between"
      element :confidence, "flex items-center gap-2"
      element :bars, "flex items-end gap-0.5"
      element :bar, "w-1 rounded-full bg-success/70"
      element :bar_short, "h-1.5"
      element :bar_mid, "h-[9px]"
      element :bar_tall, "h-3"
      element :label, "#{S::MONO} text-muted-foreground"
      element :actions, "flex items-center gap-2"
      element :form, "contents"
      element :alternatives, "text-muted-foreground hover:bg-foreground/[0.06] hover:text-foreground/90 h-8 rounded-full px-3.5 text-xs " \
                             "font-medium transition-[background-color,color,scale] duration-150 active:scale-[0.96]"
      element :accept, "#{S::INK_BUTTON} flex h-8 items-center rounded-full px-3.5 text-xs font-medium"
      element :receipt, "community-assistant-ui-elements-recommendation-card-receipt text-muted-foreground flex items-center gap-2 text-xs"
      element :check, "text-success size-3.5 shrink-0"
    end
  end
end
