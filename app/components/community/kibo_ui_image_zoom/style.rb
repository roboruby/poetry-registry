# frozen_string_literal: true

module Community
  module KiboUiImageZoom
    # The zoom's classes: the image invisible in its place while zoomed, the
    # round zoom button at the image's top right, a dialog that fills the
    # window with no frame of its own, a backdrop that fades to the
    # background colour with a blur, the zoomed copy turning about its top
    # left on a transform transition, and the round unzoom button at the
    # window's top right. Both transitions stop under reduced motion.
    class Style < Poetry::Core::Style
      base "group/kibo-ui-image-zoom relative"

      element :content, "group-data-[zoomed]/kibo-ui-image-zoom:invisible"
      element :ghost, "pointer-events-none absolute inset-0 hidden group-data-[found]/kibo-ui-image-zoom:block"
      element :button, "absolute top-2.5 right-2.5 m-0 size-10 cursor-zoom-in touch-manipulation appearance-none rounded-full " \
                       "border-none bg-foreground/70 p-2 text-background outline-offset-2"
      element :icon, "size-6"
      element :dialog, "fixed inset-0 m-0 h-dvh max-h-none w-dvw max-w-none overflow-hidden border-0 bg-transparent p-0 " \
                       "backdrop:hidden"
      element :overlay, "absolute inset-0 bg-background/80 backdrop-blur-md transition-all data-[state=hidden]:bg-transparent " \
                        "data-[state=hidden]:backdrop-blur-none motion-reduce:transition-none"
      element :stage, "relative size-full"
      element :image, "absolute max-w-none origin-top-left cursor-zoom-out transition-transform motion-reduce:transition-none"
      element :close, "absolute top-5 right-5 z-[1] m-0 size-10 cursor-zoom-out touch-manipulation appearance-none rounded-full " \
                      "border-none bg-foreground/70 p-2 text-background outline-offset-2"
    end
  end
end
