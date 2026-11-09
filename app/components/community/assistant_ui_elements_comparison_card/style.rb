# frozen_string_literal: true

module Community
  module AssistantUiElementsComparisonCard
    # Style dictionary: the paper card, option columns (field, or the chart-2
    # tint for the pick), trait rows and the reason.
    class Style < Poetry::Core::Style
      S = Community::AssistantUiElementsSurfacesHelper

      base "#{S::PAPER} flex w-full max-w-md flex-col gap-3 rounded-2xl p-4"

      element :row, "flex gap-2"
      element :option, "#{S::FIELD} flex min-w-0 flex-1 flex-col gap-2 rounded-xl p-3 transition-colors"
      element :option_pick, "bg-chart-2/[0.07] flex min-w-0 flex-1 flex-col gap-2 rounded-xl p-3 transition-colors"
      element :titles, "flex flex-col gap-0.5"
      element :title_row, "flex items-baseline gap-1.5"
      element :name, "truncate text-[13px] font-medium"
      element :pick, "#{S::MONO} text-chart-2 shrink-0"
      element :headline, "text-muted-foreground truncate text-xs"
      element :traits, "flex flex-col gap-1"
      element :trait, "flex items-center gap-1.5 text-xs"
      element :trait_text, "text-foreground/65 min-w-0 truncate"
      element :trait_text_absent, "text-muted-foreground min-w-0 truncate"
      element :reason, "text-muted-foreground text-xs leading-relaxed"
    end
  end
end
