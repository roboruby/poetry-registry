# frozen_string_literal: true

module Community
  module ManifestLinkedinPost
    # Style dictionary for the post card. The LinkedIn blue is the brand's own.
    class Style < Poetry::Core::Style
      base "block w-full min-w-0"

      element :card, "rounded-xl border bg-card text-card-foreground"
      element :pad, "p-4"
      element :head, "flex gap-3"
      element :avatar, "flex size-12 shrink-0 items-center justify-center rounded-full bg-[#0A66C2] font-semibold text-white"
      element :avatar_image, "size-12 shrink-0 rounded-full object-cover"
      element :who, "min-w-0 flex-1"
      element :who_row, "flex items-start justify-between"
      element :name, "text-sm font-semibold"
      element :headline, "line-clamp-1 text-xs text-muted-foreground"
      element :time, "text-xs text-muted-foreground"
      element :logo_link, "text-[#0A66C2] transition-colors hover:text-[#004182]"
      element :content, "text-sm whitespace-pre-wrap"
      element :link, "font-semibold text-[#0a66c2]"
      element :more, "cursor-pointer text-sm text-muted-foreground transition-colors hover:text-foreground"
      element :image, "max-h-[400px] w-full object-cover"
      element :stats, "flex items-center justify-between px-4 py-2 text-xs text-muted-foreground"
      element :reaction, "rounded-full ring-2 ring-card"
      element :footer, "flex justify-end border-t px-4 py-2"
      element :repost, "inline-flex items-center gap-2 rounded-md px-4 py-2 text-sm text-muted-foreground transition-colors hover:bg-muted"
    end
  end
end
