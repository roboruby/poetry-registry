# frozen_string_literal: true

module Community
  module AssistantUiElementsMediaPlayer
    # The original's surface recipes (paper, field, inkButton, mono) are
    # inlined here, since elements-surfaces is not a Poetry item. A held
    # video's play button leaves once the root is armed.
    class Style < Poetry::Core::Style
      base "group/media-player block w-full"

      element :audio, "flex w-full max-w-md items-center gap-3 rounded-2xl p-3 bg-background border border-border/60 dark:bg-popover"
      element :artwork, "size-10 shrink-0 rounded-lg object-cover"
      element :toggle, "flex size-9 shrink-0 items-center justify-center rounded-full bg-foreground text-background " \
                       "transition-[opacity,scale] duration-150 ease-[cubic-bezier(0.23,1,0.32,1)] hover:opacity-90 active:scale-[0.96] " \
                       "motion-reduce:transition-none forced-colors:border disabled:cursor-default disabled:opacity-40"
      element :body, "flex min-w-0 grow basis-16 flex-col gap-1.5"
      element :title, "truncate text-[13.5px] font-medium"
      element :seek, "accent-foreground w-full"
      element :time, "font-mono text-[11px] tracking-tight text-muted-foreground tabular-nums"
      element :error, "text-muted-foreground text-xs"
      element :video, "flex w-full max-w-xl flex-col gap-2"
      element :frame, "relative overflow-hidden rounded-xl bg-foreground/[0.04] forced-colors:border dark:bg-foreground/[0.06]"
      element :start, "absolute inset-0 flex items-center justify-center group-data-[armed=true]/media-player:hidden"
      element :start_mark, "flex size-11 items-center justify-center rounded-full bg-foreground text-background " \
                           "transition-[opacity,scale] duration-150 ease-[cubic-bezier(0.23,1,0.32,1)] hover:opacity-90 active:scale-[0.96] " \
                           "motion-reduce:transition-none forced-colors:border"
      element :media, "block max-w-full"
      element :meta, "flex min-w-0 items-center gap-2 px-1"
      element :meta_title, "min-w-0 flex-1 truncate text-[13.5px] font-medium"
      element :length, "shrink-0 font-mono text-[11px] tracking-tight text-muted-foreground tabular-nums"
    end
  end
end
