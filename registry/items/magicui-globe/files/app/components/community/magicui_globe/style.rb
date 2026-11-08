# frozen_string_literal: true

module Community
  module MagicuiGlobe
    # The globe's classes: a centered square over its parent, and a canvas
    # that fades in once the controller has drawn it.
    class Style < Poetry::Core::Style
      base "absolute inset-0 mx-auto aspect-square w-full max-w-150"
      element :canvas, "size-full cursor-grab touch-pan-y opacity-0 outline-none transition-opacity duration-500 " \
                       "contain-[layout_paint_size] focus-visible:ring-2 focus-visible:ring-ring data-[dragging]:cursor-grabbing " \
                       "data-[ready]:opacity-100 motion-reduce:transition-none"
    end
  end
end
