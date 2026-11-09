# frozen_string_literal: true

module Community
  module AssistantUiVoice
    # Style dictionary for the voice control bar. The root's data-status,
    # data-muted and data-state choose the region and the dot colour through
    # group-data classes, so the controller flips one attribute.
    class Style < Poetry::Core::Style
      base "group/voice flex items-center gap-2 border-b px-4 py-2"

      element :dot, "size-2.5 shrink-0 rounded-full transition-all duration-300 " \
                    "group-data-[state=idle]/voice:bg-muted-foreground " \
                    "group-data-[state=connecting]/voice:animate-pulse group-data-[state=connecting]/voice:bg-warning " \
                    "group-data-[state=connecting]/voice:motion-reduce:animate-none " \
                    "group-data-[state=listening]/voice:bg-success group-data-[state=speaking]/voice:bg-success " \
                    "group-data-[state=muted]/voice:bg-destructive"
      element :connect, "hidden group-data-[status=ended]/voice:contents"
      element :connecting, "hidden text-sm text-muted-foreground group-data-[status=starting]/voice:inline"
      element :mute, "contents group-data-[muted=true]/voice:hidden group-data-[status=ended]/voice:hidden group-data-[status=starting]/voice:hidden"
      element :unmute, "hidden group-data-[muted=true]/voice:contents group-data-[status=ended]/voice:hidden group-data-[status=starting]/voice:hidden"
      element :disconnect, "contents group-data-[status=ended]/voice:hidden group-data-[status=starting]/voice:hidden"
      element :orb, "inline-flex"
    end
  end
end
