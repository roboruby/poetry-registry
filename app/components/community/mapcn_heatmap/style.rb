# frozen_string_literal: true

module Community
  module MapcnHeatmap
    # Style dictionary for the heatmap: a card-coloured box the map fills,
    # and the legend card over its top left corner.
    class Style < Poetry::Core::Style
      base "relative h-full w-full min-w-0 bg-card"

      element :legend, "absolute top-4 left-4 z-10 rounded-lg border bg-card/90 px-3 py-2.5 backdrop-blur-sm"
      element :title, "text-sm font-medium text-foreground"
      element :ramp, "mt-3 h-2 w-full rounded-full"
      element :scale, "flex items-center justify-between pt-1.5 text-[10px] text-muted-foreground"
    end
  end
end
