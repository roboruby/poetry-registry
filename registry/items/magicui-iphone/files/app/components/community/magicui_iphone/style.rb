# frozen_string_literal: true

module Community
  module MagicuiIphone
    # Style dictionary for the mockup: the frame in the theme's border
    # color, the bezel and details on its surfaces, the screen media
    # filling its clipped area.
    class Style < Poetry::Core::Style
      base "relative inline-block w-full align-middle leading-none"

      element :screen, "pointer-events-none absolute z-0 overflow-hidden"
      element :media, "block size-full object-cover"
      element :image, "block size-full object-cover object-top"
      element :svg, "absolute inset-0 size-full"
      element :frame, "fill-border"
      element :frame_screen, "fill-border stroke-border"
      element :bezel, "fill-background"
      element :detail, "fill-muted"
    end
  end
end
