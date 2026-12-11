# frozen_string_literal: true

module Community
  module CultUiLoadingCarousel
    # The loading carousel's classes, the original's own: a muted rounded
    # box as wide as its container up to 72rem; each picture covering a
    # slide of the chosen shape; the words over a picture white on the
    # picture (its own overlay darkens it from the bottom when asked); the
    # round previous and next buttons over the picture's middle; and the
    # muted row under it, the bars stacked over the words, or beside the
    # count when the words sit over the picture. A bar is a faint track
    # with a fill: filling, the current bar's fill is drawn by the
    # controller over the interval and rests full; lit, only the current
    # bar's fill shows, easing in over 300 ms. The box's shadow, its rise
    # on load and what reduced motion stops live in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "mx-auto w-full max-w-6xl overflow-hidden rounded-xl bg-muted"

      element :frame, "w-full overflow-hidden rounded-xl"
      element :stage, "relative w-full"
      element :slide, "relative w-full overflow-hidden"
      element :slide_video, "aspect-video"
      element :slide_square, "aspect-square"
      element :slide_wide, "aspect-[2/1]"
      element :image, "absolute inset-0 size-full object-cover"
      element :gradient, "absolute inset-0 bg-linear-to-t from-black/90 via-black/20 to-transparent"
      element :tip, "absolute right-0 left-0 min-w-0 p-4 sm:p-6 md:p-8"
      element :tip_top, "top-0"
      element :tip_bottom, "bottom-0"
      element :tip_link, "block min-w-0 rounded-sm focus-visible:ring-2 focus-visible:ring-white/70 focus-visible:outline-none"
      element :tip_text, "text-center text-base leading-relaxed font-medium tracking-tight text-pretty wrap-break-word " \
                         "text-white sm:text-lg md:text-left md:text-xl lg:text-2xl lg:font-bold"
      element :previous, "cn-carousel-previous absolute top-1/2 left-2 size-10 -translate-y-1/2 transition-transform " \
                         "active:scale-[0.96]"
      element :next, "cn-carousel-next absolute top-1/2 right-2 size-10 -translate-y-1/2 transition-transform active:scale-[0.96]"
      element :footer, "bg-muted p-4 sm:p-5"
      element :footer_compact, "bg-muted p-4 sm:p-5 lg:px-4 lg:py-3"
      element :row, "flex min-w-0 flex-col items-start justify-between gap-3 sm:flex-row sm:items-center"
      element :row_stacked, "flex min-w-0 flex-col items-start justify-between gap-3"
      element :indicators, "flex w-full gap-2 overflow-x-auto pb-1 sm:pb-0"
      element :indicator, "group/cult-ui-loading-carousel-indicator flex h-10 min-w-8 flex-1 items-center rounded-full " \
                          "transition-transform focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-4 " \
                          "focus-visible:ring-offset-muted focus-visible:outline-none active:scale-[0.96] sm:min-w-0 sm:shrink"
      element :track, "relative h-1 w-full overflow-hidden rounded-full bg-foreground/15"
      element :fill, "absolute inset-0 origin-left rounded-full bg-foreground/70"
      element :fill_progress, "scale-x-0 group-data-[state=complete]/cult-ui-loading-carousel-indicator:scale-x-100 " \
                              "group-data-[state=current]/cult-ui-loading-carousel-indicator:scale-x-100"
      element :fill_toggle, "scale-x-0 transition-transform duration-300 ease-out " \
                            "group-data-[state=current]/cult-ui-loading-carousel-indicator:scale-x-100"
      element :caption, "flex min-w-0 items-center gap-2 text-primary"
      element :words, "max-w-full min-w-0"
      element :link, "block max-w-full rounded-sm text-base leading-tight font-medium tracking-tight text-pretty " \
                     "wrap-break-word focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-4 " \
                     "focus-visible:ring-offset-muted focus-visible:outline-none lg:text-xl xl:font-semibold"
      element :text, "block max-w-full text-base leading-tight font-medium tracking-tight text-pretty wrap-break-word " \
                     "lg:text-2xl xl:font-semibold"
      element :count, "text-sm font-medium whitespace-nowrap tabular-nums"
      element :chevron, "size-4"
    end
  end
end
