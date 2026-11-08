# frozen_string_literal: true

module Community
  module ToolUiImageGallery
    # Style dictionary for the image gallery: a bordered card holding a
    # container-query grid of rounded thumbnails that lift on hover, and a
    # full-screen lightbox on a near-black backdrop.
    class Style < Poetry::Core::Style
      base "relative w-full min-w-0 max-w-lg"

      element :card, "@container relative isolate flex w-full min-w-0 flex-col rounded-xl border bg-card text-sm text-card-foreground shadow-xs"
      element :header, "border-b border-border/60 px-4 pt-4 pb-3"
      element :title, "text-[15px] leading-tight font-semibold tracking-tight"
      element :description, "mt-1 text-sm leading-snug text-muted-foreground"
      element :body, "p-3"
      element :grid, "grid grid-cols-2 gap-2 @md:grid-cols-3 @lg:grid-cols-4"
      element :item, "group relative cursor-pointer"
      element :thumb, "absolute inset-0 z-20 size-full rounded-lg outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2"
      element :frame, "relative size-full overflow-hidden rounded-lg bg-muted transition-transform duration-200 ease-[cubic-bezier(0.4,0,0.2,1)] " \
                      "group-hover:scale-[1.02] group-active:scale-[0.98] motion-reduce:transition-none"
      element :image, "size-full object-cover"
      element :fallback, "absolute inset-0 flex flex-col items-center justify-center gap-2 p-4 text-muted-foreground"
      element :fallback_text, "line-clamp-2 text-center text-xs"
      element :lightbox, "m-0 h-full max-h-full w-full max-w-full overflow-hidden bg-transparent p-0 backdrop:bg-black/95 " \
                         "dark:backdrop:bg-black/90 focus-visible:outline-none"
      element :stage, "relative size-full"
      element :close, "absolute top-4 right-4 z-20"
      element :slide, "relative z-10 m-0 flex size-full flex-col items-center justify-center gap-4 p-8"
      element :slide_frame, "relative w-fit max-w-full overflow-hidden rounded-lg shadow-2xl"
      element :slide_image, "block h-auto max-h-[80vh] w-auto max-w-full object-contain select-none"
      element :meta, "text-center"
      element :meta_title, "text-base font-medium tracking-tight text-white"
      element :meta_line, "mt-1 text-sm text-white/60"
      element :source_link, "hover:text-white/80 hover:underline"
    end
  end
end
