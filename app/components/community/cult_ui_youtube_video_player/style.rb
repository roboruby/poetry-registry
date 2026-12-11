# frozen_string_literal: true

module Community
  module CultUiYoutubeVideoPlayer
    # The YouTube player's classes, as the original sets them: a bordered
    # card round a 16:9 muted box, the thumbnail dimmed over a muted
    # gradient, a frosted round play button with the title under it, and a
    # frosted round button in the top right corner. The card and the title
    # have a second set for the maximized card, which the controller puts
    # on as it lifts. The thumbnail and the overlay leave once the video
    # plays, and the corner button's icons swap and turn while maximized;
    # what moves (the card, the backdrop, the corner's fade) is the item's
    # stylesheet.
    class Style < Poetry::Core::Style
      base "group/youtube-video-player relative"

      # The card wears `relative block w-full` in the page and `m-auto` once
      # lifted: it is a popover, whose own styles would otherwise hide it
      # while closed and size it to its content.
      element :card, "relative block w-full overflow-hidden rounded-xl border bg-card text-card-foreground shadow-lg"
      element :expanded_card, "pointer-events-auto m-auto block aspect-video max-h-[90vh] w-[90vw] max-w-[1200px] " \
                              "overflow-hidden rounded-lg border bg-card text-card-foreground shadow-xl"
      element :player, "relative aspect-video bg-muted"
      element :thumbnail, "absolute inset-0 bg-linear-to-br from-muted to-muted/80 group-data-[playing]/youtube-video-player:hidden"
      element :image, "absolute inset-0 h-full w-full object-cover opacity-70"
      element :overlay, "absolute inset-0 z-10 flex flex-col items-center justify-center " \
                        "group-data-[playing]/youtube-video-player:hidden"
      element :play, "relative h-16 w-16 rounded-full border border-border/20 bg-background/80 p-0 backdrop-blur-sm " \
                     "hover:bg-secondary/80 focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 " \
                     "focus-visible:ring-offset-background focus-visible:outline-none md:h-20 md:w-20"
      element :play_icon, "size-4 translate-x-[2px] fill-primary text-primary"
      element :title, "mt-4 max-w-xs text-center text-sm font-medium text-secondary/90 md:max-w-md md:text-base"
      element :expanded_title, "mt-4 max-w-xs text-center text-sm font-medium text-foreground/90 md:max-w-md md:text-base"
      element :template, ""
      element :frame, "h-full w-full border-0"
      element :controls, "absolute top-2 right-2 z-20"
      element :press, "hover:scale-105 active:scale-95"
      # The site's button carries a transparent border, which the demo's
      # border-secondary colours.
      element :expand, "h-8 w-8 rounded-full border border-transparent bg-background/40 backdrop-blur-sm " \
                       "hover:bg-background/60 focus-visible:ring-ring/50 md:h-9 md:w-9"
      element :turn, "flex group-data-[expanded]/youtube-video-player:rotate-180"
      element :maximize_icon, "size-4 group-data-[expanded]/youtube-video-player:hidden"
      element :minimize_icon, "hidden size-4 group-data-[expanded]/youtube-video-player:block"
      element :backdrop, "fixed inset-0 z-40 h-full w-full bg-background/80 backdrop-blur-sm"
    end
  end
end
