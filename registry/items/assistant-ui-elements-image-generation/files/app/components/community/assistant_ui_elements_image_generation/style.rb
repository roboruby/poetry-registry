# frozen_string_literal: true

module Community
  module AssistantUiElementsImageGeneration
    # The original's classes; the state-keyed rules live in the item's css.
    class Style < Poetry::Core::Style
      SURFACES = Community::AssistantUiElementsSurfacesHelper

      base "community-assistant-ui-elements-image-generation flex w-52 flex-col gap-2.5"

      element :frame, "#{SURFACES::PAPER} relative aspect-square w-full overflow-hidden rounded-2xl"
      element :dots, "absolute inset-0 grid grid-cols-8 place-items-center p-6"
      element :dot, "size-1 rounded-full bg-foreground/20 transition-opacity duration-500"
      element :art, "absolute inset-0 transition-[opacity,filter] duration-1000 ease-out motion-reduce:transition-none"
      element :size, "#{SURFACES::MONO} absolute end-2.5 top-2.5 tabular-nums"
      element :caption, "flex items-center justify-between gap-2"
      element :prompt, "min-w-0 flex-1 truncate text-xs text-muted-foreground"
      element :form, "shrink-0"
      element :regenerate, "#{SURFACES::GHOST_BUTTON} size-6 shrink-0"
      element :icon, "size-3 shrink-0"
    end
  end
end
