# frozen_string_literal: true

module Community
  module MapcnMap
    # Style dictionary for the map: a relative box the canvas fills, a soft
    # veil with three pulsing dots while the style loads, and a quiet
    # message when the map cannot load.
    class Style < Poetry::Core::Style
      base "relative h-full w-full min-w-0 overflow-hidden"

      element :canvas, "absolute! inset-0"
      element :loader, "absolute inset-0 z-10 flex items-center justify-center bg-background/50 backdrop-blur-xs"
      element :dots, "flex gap-1"
      element :dot, "size-1.5 rounded-full bg-muted-foreground/60 animate-pulse motion-reduce:animate-none"
      element :error, "absolute inset-0 z-10 flex items-center justify-center bg-muted p-4 text-center text-sm text-muted-foreground"
    end
  end
end
