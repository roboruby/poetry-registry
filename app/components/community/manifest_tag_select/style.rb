# frozen_string_literal: true

module Community
  module ManifestTagSelect
    # Style dictionary for the tag select: a card of rounded tag pills, a
    # chosen tag filled with the foreground colour, and a Clear link and
    # Validate button below.
    class Style < Poetry::Core::Style
      base "flex w-full min-w-0 flex-col gap-2 rounded-lg bg-card p-4"

      element :tags, "flex flex-wrap gap-2"
      element :tag, "group inline-flex cursor-pointer items-center gap-1 rounded-full border border-border bg-background px-2.5 py-0.5 text-xs text-foreground transition-colors hover:bg-muted " \
                    "data-[selected=true]:border-foreground data-[selected=true]:bg-foreground data-[selected=true]:text-background data-[selected=true]:hover:bg-foreground " \
                    "sm:gap-1.5 sm:px-3 sm:py-1 sm:text-sm"
      element :tick, "hidden size-3 group-data-[selected=true]:block sm:size-3.5"
      element :actions, "flex items-center justify-between gap-2"
      element :clear, "inline-flex cursor-pointer items-center gap-1 text-xs text-muted-foreground transition-colors hover:text-foreground [&[hidden]]:hidden"
    end
  end
end
