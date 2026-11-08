# frozen_string_literal: true

module Community
  module MagicuiAndroid
    # Style dictionary for the mockup: the frame in the theme's border
    # color, the bezel and camera ring on its surface, the screen media
    # filling its clipped area.
    class Style < Poetry::Core::Style
      base "relative inline-block w-full align-middle leading-none"

      element :screen, "pointer-events-none absolute z-0 overflow-hidden"
      element :media, "block size-full object-cover"
      element :image, "block size-full object-cover"
      element :svg, "absolute inset-0 size-full"
      element :frame, "fill-border"
      element :screen_edge, "fill-border stroke-border"
      element :bezel, "fill-background"
    end
  end
end
