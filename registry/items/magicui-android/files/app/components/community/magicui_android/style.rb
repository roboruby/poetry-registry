# frozen_string_literal: true

module Community
  module MagicuiAndroid
    # Style dictionary for the mockup: the frame in the theme's border
    # color, the bezel and camera ring on its surface. The screen media is
    # sized from the frame's origin as the original's is (an image to the
    # whole 433 x 882 frame, a video to 380 x 820) and cut by the screen's
    # rounded corners; offsets and sizes are shares of the 360 x 800 screen.
    class Style < Poetry::Core::Style
      base "relative inline-block w-full align-middle leading-none"

      element :screen, "pointer-events-none absolute overflow-hidden"
      element :media, "absolute top-[-1.75%] left-[-2.5%] block h-[102.5%] w-[105.5556%] max-w-none object-cover"
      element :image, "absolute top-[-1.75%] left-[-2.5%] block h-[110.25%] w-[120.2778%] max-w-none object-cover"
      element :svg, "absolute inset-0 size-full"
      element :frame, "fill-border"
      element :screen_edge, "fill-border stroke-border"
      element :bezel, "fill-background"
    end
  end
end
