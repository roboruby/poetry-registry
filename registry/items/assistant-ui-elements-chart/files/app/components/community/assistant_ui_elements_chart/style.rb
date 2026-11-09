# frozen_string_literal: true

module Community
  module AssistantUiElementsChart
    # The card is the shared elements PAPER surface. The original's blue is
    # the theme's chart-2 (one token in light and dark).
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} flex w-full max-w-sm flex-col gap-3 rounded-2xl p-4"

      element :header, "flex items-baseline justify-between"
      element :label, "#{Community::AssistantUiElementsSurfacesHelper::MONO} text-muted-foreground"
      element :value, "text-2xl font-medium tracking-tight tabular-nums"
      element :svg, "h-[88px] w-full overflow-visible"
      element :baseline, "stroke-foreground/[0.08]"
      element :area, "fill-chart-2/12"
      element :line, "stroke-chart-2"
      element :dot, "fill-chart-2"
      element :bar, "community-assistant-ui-elements-chart-bar fill-foreground/25"
      element :bar_last, "community-assistant-ui-elements-chart-bar fill-chart-2"
    end
  end
end
