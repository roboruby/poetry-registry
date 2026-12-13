# frozen_string_literal: true

module Community
  module KiboUiComparison
    # Style dictionary: a clipped, unselectable frame, two layers filling it
    # and clipped at --kibo-ui-comparison-position (the clip rules live in
    # the item's css), and a 40px full-height handle centred on that
    # position, grabbable in the drag mode.
    class Style < Poetry::Core::Style
      base "relative isolate w-full min-w-0 touch-pan-y select-none overflow-hidden outline-none " \
           "focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-inset"

      element :left, "absolute inset-0 h-full w-full object-cover community-kibo-ui-comparison-left"
      element :right, "absolute inset-0 h-full w-full object-cover community-kibo-ui-comparison-right"
      element :handle, "absolute top-0 z-50 flex h-full w-10 -translate-x-1/2 items-center justify-center " \
                       "community-kibo-ui-comparison-handle"
      element :handle_drag, "cursor-grab active:cursor-grabbing"
      element :bar, "absolute left-1/2 h-full w-1 -translate-x-1/2 bg-background"
      element :grip, "z-50 flex items-center justify-center rounded-sm bg-background px-0.5 py-1"
    end
  end
end
