# frozen_string_literal: true

module Community
  module ToolUiXPost
    # Style dictionary for the X post card.
    class Style < Poetry::Core::Style
      base "flex w-full min-w-0 max-w-xl flex-col gap-3"

      element :card, "rounded-xl border bg-card p-3 text-card-foreground shadow-sm"
      element :row, "flex gap-3"
      element :avatar, "size-10 shrink-0 rounded-full object-cover"
      element :main, "min-w-0 flex-1"
      element :top, "flex items-start justify-between gap-2"
      element :author, "flex min-w-0 items-center gap-1"
      element :name, "truncate font-semibold"
      element :verified, "size-[18px] shrink-0 text-primary"
      element :muted, "truncate text-muted-foreground"
      element :fixed_muted, "shrink-0 text-muted-foreground"
      element :logo, "size-4 shrink-0 text-muted-foreground/40"
      element :body, "text-[15px] leading-normal text-pretty break-words whitespace-pre-wrap"
      element :media, "mt-2 w-full overflow-hidden rounded-xl bg-muted"
      element :media_item, "size-full object-cover"
      element :video, "size-full object-contain"
      element :quote, "mt-2 rounded-xl border p-3 transition-colors hover:bg-muted/30"
      element :quote_head, "flex min-w-0 items-center gap-1"
      element :quote_avatar, "size-4 rounded-full object-cover"
      element :quote_verified, "size-3.5 shrink-0 text-primary"
      element :quote_text, "mt-1.5"
      element :quote_media, "mt-2 rounded-lg"
      element :preview, "mt-2 block overflow-hidden rounded-xl border"
      element :preview_link, "transition-colors hover:bg-muted/50"
      element :preview_image, "h-48 w-full object-cover"
      element :preview_body, "p-3"
      element :domain, "text-xs text-muted-foreground"
      element :title, "font-medium text-pretty"
      element :description, "line-clamp-2 text-sm text-muted-foreground text-pretty"
      element :actions, "mt-3 flex items-center gap-4"
      element :action, "h-auto gap-1.5 px-2 py-1"
      element :like, "hover:bg-destructive/10 hover:text-destructive"
      element :liked, "text-destructive"
      element :share, "hover:bg-primary/10 hover:text-primary"
    end
  end
end
