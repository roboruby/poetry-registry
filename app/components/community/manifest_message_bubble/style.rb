# frozen_string_literal: true

module Community
  module ManifestMessageBubble
    # Style dictionary for the message bubble: a row that reverses for
    # your own messages, a rounded bubble with its tail corner squared,
    # muted for others and primary for you, and small metadata below.
    class Style < Poetry::Core::Style
      base "flex w-full min-w-0 gap-2 data-[own=true]:flex-row-reverse"

      element :avatar, "size-8 shrink-0 rounded-full **:data-[slot=avatar-fallback]:bg-primary " \
                       "**:data-[slot=avatar-fallback]:text-primary-foreground **:data-[slot=avatar-fallback]:text-xs " \
                       "**:data-[slot=avatar-fallback]:font-semibold"
      element :column, "flex max-w-[75%] min-w-0 flex-col"
      element :own_column, "items-end"

      element :bubble, "rounded-2xl px-4 py-2"
      element :voice_bubble, "flex items-center gap-3 rounded-2xl px-4 py-3"
      element :theirs, "rounded-bl-md bg-muted"
      element :mine, "rounded-br-md bg-primary text-primary-foreground"
      element :message, "text-sm"

      element :image_box, "overflow-hidden rounded-2xl"
      element :image_theirs, "rounded-bl-md"
      element :image_mine, "rounded-br-md"
      element :image, "h-auto w-full max-w-[280px] object-cover"
      element :caption, "px-3 py-2"
      element :caption_theirs, "bg-muted"
      element :caption_mine, "bg-primary text-primary-foreground"

      element :play, "group/play flex size-8 shrink-0 cursor-pointer items-center justify-center rounded-full transition-colors"
      element :play_theirs, "bg-foreground/10 hover:bg-foreground/20"
      element :play_mine, "bg-primary-foreground/20 hover:bg-primary-foreground/30"
      element :play_icon, "ml-0.5 size-4 fill-current group-data-[playing]/play:hidden"
      element :pause_icon, "hidden size-4 fill-current group-data-[playing]/play:block"
      element :track_row, "flex flex-1 items-center gap-2"
      element :track, "h-1 min-w-16 flex-1 overflow-hidden rounded-full bg-current/20"
      element :progress, "h-full rounded-full bg-current transition-all duration-100 motion-reduce:transition-none"
      element :clock, "text-xs font-medium tabular-nums"

      element :meta, "mt-1 flex items-center gap-1"
      element :meta_mine, "justify-end"
      element :time, "text-[10px] text-muted-foreground"
      element :tick, "size-3 text-muted-foreground"
      element :tick_read, "size-3 text-foreground"

      element :reactions, "mt-1.5 flex flex-wrap items-center gap-1"
      element :reactions_mine, "justify-end"
      element :chip, "group/chip inline-flex cursor-pointer items-center gap-0.5 rounded-full border bg-card px-1.5 py-0.5 " \
                     "text-xs transition-colors hover:bg-muted data-[reacted]:border-primary/50 data-[reacted]:bg-primary/15"
      element :chip_count, "text-muted-foreground group-data-[reacted]/chip:text-primary"
      element :picker, "inline-flex size-6 cursor-pointer items-center justify-center rounded-full border bg-card " \
                       "transition-colors hover:bg-muted"
      element :picker_icon, "size-3.5 text-muted-foreground"
      element :menu, "grid w-auto min-w-0 grid-cols-5 gap-1 p-2"
      element :emoji, "flex size-8 cursor-pointer items-center justify-center rounded p-0 text-lg hover:bg-muted"
    end
  end
end
