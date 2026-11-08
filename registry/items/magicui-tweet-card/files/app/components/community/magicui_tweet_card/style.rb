# frozen_string_literal: true

module Community
  module MagicuiTweetCard
    # Style dictionary: the bordered card, its header, the linked and plain
    # runs of the text, and the media, all on theme tokens.
    class Style < Poetry::Core::Style
      base "relative flex h-fit shrink-0 w-full max-w-lg flex-col gap-4 overflow-hidden rounded-xl border p-5"

      element :header, "flex flex-row items-start justify-between tracking-normal"
      element :author, "flex items-center space-x-3"
      element :avatar, "overflow-hidden rounded-full border border-border/50"
      element :name, "flex items-center font-medium whitespace-nowrap text-foreground transition-opacity hover:opacity-80"
      element :verified, "ml-1 inline size-4 text-chart-2"
      element :handle, "text-sm text-muted-foreground transition-colors hover:text-foreground"
      element :bird, "size-5 items-start text-muted-foreground transition-all ease-in-out hover:scale-105 hover:text-foreground"
      element :body, "text-[15px] leading-relaxed tracking-normal wrap-break-word"
      element :entity, "text-[15px] font-normal text-muted-foreground transition-colors hover:text-foreground"
      element :text, "text-[15px] font-normal text-foreground"
      element :media, "flex flex-1 items-center justify-center"
      element :video, "max-w-full rounded-xl border shadow-sm"
      element :photos, "relative flex transform-gpu snap-x snap-mandatory gap-4 overflow-x-auto"
      element :photo, "h-64 w-5/6 shrink-0 snap-center snap-always rounded-xl border object-cover shadow-sm"
      element :card_image, "h-64 rounded-xl border object-cover shadow-sm"
      element :not_found, "text-center"
    end
  end
end
