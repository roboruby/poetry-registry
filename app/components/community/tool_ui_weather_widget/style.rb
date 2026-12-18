# frozen_string_literal: true

module Community
  module ToolUiWeatherWidget
    # Style dictionary for the weather card. The sky, the fluid type and
    # the height queries live in the item's stylesheet, under the
    # community-tool-ui-weather-widget- classes used here.
    class Style < Poetry::Core::Style
      base "isolate w-full max-w-md"

      element :card, "community-tool-ui-weather-widget-card relative overflow-clip rounded-2xl"
      element :island, "pointer-events-none absolute inset-0 overflow-hidden"
      element :scene, "absolute inset-0 overflow-hidden"
      element :overlay, "absolute inset-0 z-10 flex select-none flex-col"
      element :current, "flex flex-col items-start px-6 pt-6"
      element :location, "community-tool-ui-weather-widget-location font-medium leading-[1.08] tracking-tight"
      element :reading, "-mt-0.5 flex items-start gap-1"
      element :temperature, "community-tool-ui-weather-widget-temperature font-[250] tabular-nums leading-[1.02] tracking-[-0.015em]"
      element :degree, "community-tool-ui-weather-widget-degree mt-2 font-[250] tabular-nums"
      element :range, "community-tool-ui-weather-widget-range mt-0.5 flex items-center gap-3 font-medium tabular-nums"
      element :forecast, "px-3 pb-3"
      element :strip, "community-tool-ui-weather-widget-strip relative"
      element :shine, "community-tool-ui-weather-widget-shine pointer-events-none absolute inset-0 z-10 rounded-xl transition-opacity duration-300 ease-out"
      element :glass, "community-tool-ui-weather-widget-glass relative overflow-hidden rounded-xl px-3 py-2.5"
      element :glow, "community-tool-ui-weather-widget-glow pointer-events-none absolute inset-0 mix-blend-color-dodge transition-opacity duration-300 ease-out"
      element :days, "relative flex items-center justify-between"
      element :day, "flex flex-1 flex-col items-center gap-0.5 tabular-nums"
      element :label, "text-[10px] uppercase tracking-[0.08em]"
      element :icon, "community-tool-ui-weather-widget-icon my-0.5 size-5"
      element :high, "text-[15px] leading-[1.2] tracking-[-0.01em]"
      element :low, "text-[12px] font-normal leading-[1.3]"
    end
  end
end
