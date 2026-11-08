# frozen_string_literal: true

module Community
  module ManifestYoutubePost
    # Style dictionary for the YouTube post card. The play button keeps
    # YouTube's own red logo.
    class Style < Poetry::Core::Style
      base "w-full min-w-0 max-w-md shrink-0 overflow-hidden rounded-xl border bg-card text-card-foreground"

      element :stage, "relative aspect-video bg-black"
      element :thumb, "size-full object-cover"
      element :play, "absolute inset-0 flex cursor-pointer items-center justify-center"
      element :logo, "h-10 w-14 transition-transform hover:scale-105"
      element :duration, "absolute right-2 bottom-2 rounded bg-black/80 px-1.5 py-0.5 text-xs font-medium text-white"
      element :info, "p-3"
      element :row, "flex gap-3"
      element :avatar, "flex size-9 shrink-0 items-center justify-center overflow-hidden rounded-full bg-destructive text-sm font-semibold text-white"
      element :avatar_img, "size-full object-cover"
      element :text, "min-w-0 flex-1"
      element :title, "line-clamp-2 text-sm leading-tight font-semibold"
      element :channel, "mt-1.5 flex items-center gap-1 text-xs text-muted-foreground"
      element :verified, "size-3.5"
      element :stats, "text-xs text-muted-foreground"
      element :menu_button, "size-auto shrink-0 p-0 text-muted-foreground hover:bg-transparent hover:text-foreground"
    end
  end
end
