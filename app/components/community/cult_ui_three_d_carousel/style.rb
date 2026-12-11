# frozen_string_literal: true

module Community
  module CultUiThreeDCarousel
    # The carousel's classes, the original's own: a box 500 px tall that
    # clips what turns past its sides; the stage that centres the cylinder
    # (its perspective is in the item's stylesheet); the cylinder, grabbed
    # to turn it; a face per picture, as tall as the box, the picture a
    # rounded square in it with the focus ring drawn round the picture;
    # and the picture's panel, black and rounded with a margin from the
    # window's edges, the picture at its own size in the middle. The
    # cylinder's turn, each face's place on it and every motion live in the
    # item's stylesheet.
    class Style < Poetry::Core::Style
      base "relative h-[500px] w-full overflow-clip"

      element :stage, "flex h-full items-center justify-center"
      element :cylinder, "relative flex h-full origin-center cursor-grab touch-pan-y justify-center select-none " \
                         "active:cursor-grabbing"
      element :face, "group/cult-ui-three-d-carousel-face absolute flex h-full origin-center cursor-[inherit] " \
                     "items-center justify-center rounded-xl p-2 outline-none"
      element :image, "pointer-events-none aspect-square w-full rounded-xl object-cover " \
                      "group-focus-visible/cult-ui-three-d-carousel-face:ring-[3px] " \
                      "group-focus-visible/cult-ui-three-d-carousel-face:ring-ring"
      element :overlay, "dark fixed inset-0 m-5 size-auto max-h-none max-w-none items-center justify-center " \
                        "overflow-hidden rounded-3xl border-0 bg-background p-0 text-foreground outline-none " \
                        "backdrop:bg-transparent open:flex md:m-36 lg:mx-[19rem]"
      element :picture, "max-h-full max-w-full rounded-lg shadow-lg"
      element :close, "sr-only"
    end
  end
end
