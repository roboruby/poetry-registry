# frozen_string_literal: true

module Community
  module ToolUiAudio
    # Style dictionary for the audio card: a bordered card, the full
    # player's cover, slider and times, the compact row's blurred backdrop,
    # thumbnail and progress bar, and the round play button whose icon
    # swaps on the root's data-playing.
    class Style < Poetry::Core::Style
      base "group/audio relative w-full"

      variant :variant, {
        full: "min-w-52 max-w-sm",
        compact: "min-w-72 max-w-md"
      }

      element :card, "relative isolate flex w-full min-w-0 flex-col overflow-hidden rounded-xl border bg-card text-sm shadow-xs"
      element :image, "absolute inset-0 h-full w-full object-cover"

      element :cover, "relative aspect-[4/3] w-full overflow-hidden bg-muted"
      element :body, "flex flex-col gap-5 p-4"
      element :title, "line-clamp-2 font-semibold leading-snug text-foreground"
      element :description, "line-clamp-2 text-sm leading-snug text-muted-foreground"
      element :controls, "flex items-start gap-3"
      element :seek, "flex flex-1 flex-col gap-2"
      # The original's code asks for a filled thumb and a foreground range,
      # but its selectors name parts its slider does not have, so its page
      # shows the slider's own hollow thumb and primary range: so does this.
      element :slider, "cursor-pointer"
      element :times, "flex items-center justify-between text-xs tabular-nums text-muted-foreground"

      element :compact, "relative flex w-full items-center gap-3 overflow-hidden p-3"
      element :backdrop, "pointer-events-none absolute -left-1/4 top-1/2 h-[200%] w-auto -translate-y-1/2 object-cover opacity-40 blur-2xl saturate-150"
      element :backdrop_veil, "pointer-events-none absolute inset-0 bg-gradient-to-r from-card/60 to-card/90"
      element :thumb, "relative size-12 shrink-0 overflow-hidden rounded-lg shadow-lg ring-1 ring-background/20"
      element :compact_text, "relative flex min-w-0 flex-1 flex-col justify-center"
      element :compact_title, "truncate text-sm font-semibold leading-tight text-foreground"
      element :compact_description, "mt-0.5 truncate text-xs leading-tight text-muted-foreground"
      element :compact_progress, "mt-1 flex items-center gap-2"
      element :bar_track, "relative h-1 flex-1 overflow-hidden rounded-full bg-foreground/20"
      element :bar_fill, "absolute inset-y-0 left-0 rounded-full bg-foreground transition-all duration-150 motion-reduce:transition-none"
      element :compact_time, "text-xs tabular-nums text-muted-foreground"

      element :toggle_full, "-mt-4 size-10 shrink-0 rounded-full"
      element :toggle_compact, "relative size-10 shrink-0 rounded-full shadow-md"
      element :play_icon, "ml-0.5 size-4 fill-current group-data-[playing]/audio:hidden"
      element :pause_icon, "hidden size-4 fill-current group-data-[playing]/audio:block"
    end
  end
end
