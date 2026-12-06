# frozen_string_literal: true

module Community
  module MagicuiPixelImage
    # Style dictionary: a square frame, absolutely stacked tiles that fade
    # in with a keyframe (opacity 0 while waiting for their delay), and an
    # image that lifts its grayscale filter late. Reduced motion drops both.
    # The image keeps its own shape across the frame's width, as the
    # original's does (its img takes no size, so the page's max-width and
    # auto height draw a landscape photo across the top of the square).
    class Style < Poetry::Core::Style
      base "relative h-72 w-72 select-none md:h-96 md:w-96"

      element :tile, "absolute inset-0 animate-[community-magicui-pixel-image-in_1000ms_ease-out_both] motion-reduce:animate-none"
      element :img, "h-auto max-w-full rounded-[2.5rem] object-cover"
      element :gray, "grayscale animate-[community-magicui-pixel-image-color_1000ms_cubic-bezier(0.4,0,0.2,1)_both] motion-reduce:animate-none motion-reduce:grayscale-0"
    end
  end
end
