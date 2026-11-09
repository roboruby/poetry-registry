# frozen_string_literal: true

module Community
  module AssistantUiElementsDiagram
    # The original's classes: the paper surface, the mono percentage and
    # the ghost buttons come from the shared surfaces.
    class Style < Poetry::Core::Style
      S = Community::AssistantUiElementsSurfacesHelper

      base "#{S::PAPER} flex w-full max-w-md flex-col overflow-hidden rounded-2xl"

      element :header, "flex items-center gap-1 px-3 py-2"
      element :title, "min-w-0 flex-1 truncate text-[13px] font-medium"
      element :zoom, "#{S::MONO} text-muted-foreground shrink-0 tabular-nums"
      element :button, "#{S::GHOST_BUTTON} size-7 shrink-0"
      element :expand, "#{S::GHOST_BUTTON} size-7 shrink-0 disabled:pointer-events-none disabled:opacity-30"
      element :viewport, "border-foreground/[0.07] flex min-h-[10rem] items-center justify-center overflow-hidden border-t p-4"
      element :canvas, "origin-center transition-transform duration-200 ease-out motion-reduce:transition-none"
    end
  end
end
