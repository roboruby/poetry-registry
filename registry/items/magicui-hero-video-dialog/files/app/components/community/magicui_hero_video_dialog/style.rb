# frozen_string_literal: true

module Community
  module MagicuiHeroVideoDialog
    # Style dictionary for the hero video dialog: the original's thumbnail
    # (rounded, bordered, dimmed to 80% on hover), its play button (a
    # frosted primary halo around a primary gradient disc that grows on
    # hover), a full-screen dialog with a black, blurred backdrop, and a
    # 16:9 player in a white rounded frame with a round close button above
    # it. Hover effects also answer keyboard focus. The entrance and exit
    # keyframes live in the item's css. The trigger stays an inline block,
    # as the original's bare button is, so the line it sits on leaves the
    # same descender gap under the thumbnail.
    class Style < Poetry::Core::Style
      base "relative"

      element :trigger, "group relative inline-block w-full cursor-pointer rounded-md border-0 bg-transparent p-0 " \
                        "outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50"
      element :thumbnail, "block h-auto w-full rounded-md border shadow-lg transition-all duration-200 ease-out " \
                          "group-hover:brightness-[0.8] group-focus-visible:brightness-[0.8] motion-reduce:transition-none"
      element :play, "absolute inset-0 flex scale-[0.9] items-center justify-center rounded-2xl transition-all " \
                     "duration-200 ease-out group-hover:scale-100 group-focus-visible:scale-100 motion-reduce:transition-none"
      element :halo, "flex size-28 items-center justify-center rounded-full bg-primary/10 backdrop-blur-md"
      element :disc, "relative flex size-20 scale-100 items-center justify-center rounded-full bg-linear-to-b " \
                     "from-primary/30 to-primary shadow-md transition-all duration-200 ease-out group-hover:scale-[1.2] " \
                     "group-focus-visible:scale-[1.2] motion-reduce:transition-none"
      element :play_icon, "size-8 scale-100 fill-primary-foreground text-primary-foreground transition-transform " \
                          "duration-200 ease-out group-hover:scale-105 group-focus-visible:scale-105 " \
                          "drop-shadow-[0_4px_3px_rgb(0_0_0/0.07)] motion-reduce:transition-none"
      # open:flex, never a bare display class: that would beat the UA's
      # dialog:not([open]) { display: none } and show the closed dialog.
      # The backdrop is the dialog itself, so it fades with the dialog.
      element :content, "fixed inset-0 z-50 m-0 size-full max-h-none max-w-none items-center justify-center " \
                        "overflow-visible border-0 bg-black/50 p-0 text-inherit backdrop-blur-md " \
                        "backdrop:bg-transparent open:flex"
      element :panel, "relative mx-4 aspect-video w-full max-w-4xl md:mx-0"
      element :close, "absolute -top-16 right-0 cursor-pointer rounded-full bg-foreground/50 p-2 text-xl " \
                      "text-background ring-1 backdrop-blur-md outline-none focus-visible:ring-[3px] " \
                      "focus-visible:ring-ring/50"
      element :close_icon, "size-5"
      element :frame, "relative isolate z-1 size-full overflow-hidden rounded-2xl border-2 border-white"
      element :video, "mt-0 block size-full rounded-2xl border-0"
    end
  end
end
