# frozen_string_literal: true

module Community
  module AssistantUiElementsGeoMap
    # The original's classes on the shared elements surfaces: a PAPER card,
    # a FIELD box for the map, MONO coordinates. The original's zoom bar becomes
    # two stacked buttons in the same borders; the selected marker's blue is
    # the theme's chart-2.
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} flex w-full max-w-sm flex-col overflow-hidden rounded-2xl p-2"

      element :map, "#{Community::AssistantUiElementsSurfacesHelper::FIELD} relative overflow-hidden rounded-xl"
      element :canvas, "h-full w-full"
      element :loading, "pointer-events-none absolute inset-0 z-10 flex items-center justify-center text-xs text-muted-foreground"
      element :controls, "absolute top-2.5 left-2.5 z-10 flex flex-col overflow-hidden rounded-[4px] border-2 border-foreground/10 bg-background"
      element :zoom_in, "flex size-[30px] items-center justify-center border-b border-foreground/10 bg-background text-foreground/80 " \
                        "transition-colors hover:bg-foreground/[0.06] outline-none focus-visible:ring-1 focus-visible:ring-inset focus-visible:ring-foreground/20"
      element :zoom_out, "flex size-[30px] items-center justify-center bg-background text-foreground/80 " \
                         "transition-colors hover:bg-foreground/[0.06] outline-none focus-visible:ring-1 focus-visible:ring-inset focus-visible:ring-foreground/20"
      element :control_icon, "size-4 shrink-0"
      element :marker, "group cursor-pointer rounded-full outline-none focus-visible:ring-2 focus-visible:ring-foreground/40"
      element :dot, "block size-2.5 rounded-full bg-foreground/55 ring-2 ring-background " \
                    "group-data-[selected=true]:size-4 group-data-[selected=true]:bg-chart-2"
      element :places, "mt-2 flex flex-col gap-0.5"
      element :place, "flex w-full items-start gap-3 rounded-lg px-2.5 py-2 text-start transition-colors outline-none " \
                      "hover:bg-foreground/[0.035] focus-visible:ring-1 focus-visible:ring-foreground/20 " \
                      "aria-[current=true]:bg-foreground/[0.06]"
      element :text, "min-w-0 flex-1"
      element :label, "block text-[13.5px] leading-5 break-words text-foreground/90"
      element :description, "block text-xs leading-4 break-words text-muted-foreground"
      element :coordinates, "#{Community::AssistantUiElementsSurfacesHelper::MONO} shrink-0 pt-0.5 tabular-nums text-muted-foreground"
    end
  end
end
