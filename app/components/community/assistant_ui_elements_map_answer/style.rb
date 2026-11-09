# frozen_string_literal: true

module Community
  module AssistantUiElementsMapAnswer
    # The original's root, map box, pin and row classes.
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} flex w-full max-w-sm flex-col overflow-hidden rounded-2xl"

      element :map, "#{Community::AssistantUiElementsSurfacesHelper::FIELD} relative h-40"
      element :svg, "absolute inset-0 size-full"
      element :line, "stroke-foreground/[0.06]"
      element :route, "stroke-chart-2/60"
      element :pin, "group focus-visible:ring-foreground/30 absolute flex size-6 -translate-x-1/2 -translate-y-1/2 items-center justify-center rounded-full outline-none focus-visible:ring-1"
      element :dot, "border-background bg-foreground/45 block size-2.5 rounded-full border-2 transition-all duration-200 motion-reduce:transition-none " \
                    "group-data-[active=true]:bg-chart-2 group-data-[active=true]:size-3.5"
      element :list, "flex flex-col"
      element :row, "border-foreground/[0.06] flex items-baseline gap-2 border-t px-3.5 py-2 text-start transition-colors data-[active=true]:bg-foreground/[0.03]"
      element :row_button, "w-full data-[active=false]:hover:bg-foreground/[0.02]"
      element :label, "text-foreground/85 min-w-0 flex-1 truncate text-[13px]"
      element :detail, "text-muted-foreground shrink-0"
    end
  end
end
