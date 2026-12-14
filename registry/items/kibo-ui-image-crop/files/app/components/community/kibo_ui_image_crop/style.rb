# frozen_string_literal: true

module Community
  module KiboUiImageCrop
    # The image cropper's classes: a column 16px apart, its parts kept to
    # their own width; the file field as wide as its text; the crop
    # surface no taller than 277px with a crosshair, the image's frame
    # clipping the dimmed outside; and the buttons in a row 8px apart. The
    # box, its handles, the dimmed outside, the images and which part each
    # state shows are the item's stylesheet.
    class Style < Poetry::Core::Style
      base "kibo-ui-image-crop flex min-w-0 max-w-full flex-col items-start gap-4"

      element :picker, "w-fit max-w-full"
      element :content, "relative inline-block max-h-[277px] max-w-full cursor-crosshair"
      element :media, "relative max-h-[inherit] overflow-hidden"
      element :actions, "flex items-center gap-2"
    end
  end
end
