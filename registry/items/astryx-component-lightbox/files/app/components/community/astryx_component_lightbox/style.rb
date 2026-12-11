# frozen_string_literal: true

module Community
  module AstryxComponentLightbox
    # The wrapper lays out as its children. The dialog fills the viewport
    # and paints nothing itself; its backdrop is the original's overlay
    # over a 2px blur (the colour is in the item's stylesheet). Inside it
    # the viewer wears dark, so the controls and the caption take the dark
    # tokens in both schemes, and the button restyle. The stage is a grid
    # of two rows that every page shares, the item's and the caption
    # band's, so an item sits in the same box with or without a caption.
    # The controls sit in layers over the stage that let clicks through.
    # The band, the caption and the zoom's states are in the item's
    # stylesheet.
    class Style < Poetry::Core::Style
      base "contents"

      element :dialog, "fixed inset-0 m-0 h-dvh max-h-none w-screen max-w-none overflow-hidden border-0 bg-transparent p-0 " \
                       "outline-none backdrop:backdrop-blur-[2px]"
      element :viewer, "dark astryx-component-button relative flex size-full flex-col items-center justify-center text-foreground"
      element :chrome, "pointer-events-none absolute inset-0 z-2"
      element :close, "pointer-events-auto absolute end-3 top-3 z-1 inline-flex"
      element :previous, "pointer-events-auto absolute start-3 top-1/2 z-1 inline-flex -translate-y-1/2"
      element :next, "pointer-events-auto absolute end-3 top-1/2 z-1 inline-flex -translate-y-1/2"
      element :counter, "pointer-events-auto absolute start-3 top-3 z-1 text-sm text-foreground"
      element :stage, "flex max-h-full min-h-0 max-w-full grow flex-col items-center self-stretch overflow-hidden"
      element :viewport, "relative flex min-h-0 shrink grow basis-0 cursor-default items-center justify-center self-stretch " \
                         "overflow-hidden select-none"
      element :track, "absolute inset-0 grid grid-cols-[100%] grid-rows-[minmax(0,1fr)_auto]"
      element :page, "relative col-start-1 row-span-2 row-start-1 grid min-h-0 grid-cols-[100%] grid-rows-subgrid"
      element :media, "row-start-1 flex min-h-0 min-w-0 items-center justify-center overflow-hidden"
      element :image, "pointer-events-none max-h-full max-w-full origin-top-left object-contain"
      element :video, "max-h-full max-w-full object-contain outline-none"
      element :band, "relative row-start-2 flex min-w-0 items-start justify-center text-sm"
      element :caption, "flex min-w-0 max-w-full"
      element :caption_body, "relative flex min-w-0 max-w-full"
      element :caption_text, "min-w-0 shrink px-3 pt-2"
      element :place, "invisible float-end ms-1 whitespace-pre select-none"
      element :toggle, "absolute end-3 bottom-0 cursor-pointer text-inherit underline"
      element :status, "sr-only"
    end
  end
end
