# frozen_string_literal: true

module Community
  module CultUiHoverVideoPlayer
    # The hover video player's classes: a clipped 16:9 box, the video and
    # the thumbnail filling it, the overlays stacked over them, and the
    # controls bar on a black scrim at the bottom, dark in both schemes.
    # What changes with the player's state (the thumbnail's crossfade,
    # the overlays, the controls rising in) is the item's stylesheet; the
    # icons swap on the root's data attributes here.
    class Style < Poetry::Core::Style
      base "group/hover-video-player relative isolate aspect-video w-full cursor-pointer overflow-hidden"

      element :video, "absolute inset-0 h-full w-full object-cover"
      element :frame, "pointer-events-none absolute inset-0 h-full w-full border-0"
      element :thumbnail, "pointer-events-none absolute inset-0 z-1 h-full w-full transform-gpu"
      element :image, "h-full w-full object-cover"
      element :paused_overlay, "absolute inset-0 z-10 flex items-center justify-center bg-black/50"
      element :loading_overlay, "absolute inset-0 z-20 flex items-center justify-center bg-black/50"
      element :hover_overlay, "absolute inset-0 z-30 flex items-center justify-center"
      element :controls, "dark absolute inset-x-0 bottom-0 z-40 bg-linear-to-t from-black to-transparent p-4 text-foreground"
      element :bar, "flex items-center gap-2"
      element :volume, "flex items-center gap-2"
      element :volume_slider, "w-24"
      element :progress, "mt-2"
      element :progress_slider, "w-full"

      element :play_icon, "group-data-[playing]/hover-video-player:hidden"
      element :pause_icon, "hidden group-data-[playing]/hover-video-player:block"
      element :sound_icon, "group-data-[muted]/hover-video-player:hidden"
      element :muted_icon, "hidden group-data-[muted]/hover-video-player:block"
      element :enter_pip_icon, "group-data-[pip]/hover-video-player:hidden"
      element :exit_pip_icon, "hidden group-data-[pip]/hover-video-player:block"
    end
  end
end
