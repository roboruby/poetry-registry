# frozen_string_literal: true

module Community
  module ManifestPostDetail
    # Style dictionary for the post detail card and article.
    class Style < Poetry::Core::Style
      base "block w-full min-w-0"

      # Inline and picture-in-picture card
      element :card, "flex flex-col sm:flex-row gap-4 rounded-lg border bg-card text-card-foreground p-3"
      element :card_cover, "aspect-video sm:aspect-square sm:h-24 sm:w-24 shrink-0 overflow-hidden rounded-md"
      element :cover_image, "h-full w-full object-cover"
      element :card_body, "flex flex-1 flex-col justify-between min-w-0"
      element :card_category, "mb-0.5 text-[10px] font-medium uppercase tracking-wide text-muted-foreground"
      element :card_title, "line-clamp-2 text-sm font-bold leading-tight"
      element :card_excerpt, "mt-1 line-clamp-2 text-xs text-muted-foreground"
      element :card_tags, "mt-1.5 flex flex-wrap gap-1"
      element :card_footer, "mt-3 flex flex-col gap-2 sm:flex-row sm:items-center sm:justify-between"
      element :card_meta, "flex items-center gap-2 text-xs text-muted-foreground"
      element :card_avatar, "h-4 w-4 rounded-full"
      element :expand, "shrink-0 text-muted-foreground hover:text-foreground"
      element :meta_item, "flex items-center gap-1"

      # Tags
      element :tag_small, "rounded-full bg-muted px-2.5 py-0.5 text-xs font-medium"
      element :tag_default, "rounded-full bg-muted px-3 py-1 text-xs font-medium"

      # Fullscreen article
      element :page, "bg-background text-foreground"
      element :article, "mx-auto w-full max-w-[680px] px-6 py-10"
      element :article_cover, "aspect-video w-full overflow-hidden rounded-lg mb-8"
      element :article_category, "mb-2 text-[10px] font-medium uppercase tracking-wide text-muted-foreground"
      element :article_title, "text-[32px] font-bold leading-[1.25] tracking-tight md:text-[42px]"
      element :article_tags, "mt-4 flex flex-wrap items-center gap-2"
      element :byline, "mt-8 flex items-center gap-4 border-b pb-8"
      element :byline_avatar, "h-12 w-12 rounded-full"
      element :byline_name, "font-medium"
      element :byline_meta, "flex items-center gap-3 text-sm text-muted-foreground"
      element :lede, "text-[21px] leading-[1.8] text-muted-foreground mb-8"
      element :prose, "text-[21px] leading-[1.8] tracking-[-0.003em] [&>p]:mb-8 " \
        "[&>h2]:text-[26px] [&>h2]:font-bold [&>h2]:mt-12 [&>h2]:mb-4 [&>h2]:leading-[1.3] " \
        "[&>h3]:text-[22px] [&>h3]:font-bold [&>h3]:mt-10 [&>h3]:mb-3 [&>h3]:leading-[1.3] " \
        "[&>ul]:mb-8 [&>ul]:pl-6 [&>ul>li]:mb-2 [&>ol]:mb-8 [&>ol]:pl-6 [&>ol>li]:mb-2 " \
        "[&>blockquote]:border-l-4 [&>blockquote]:border-foreground [&>blockquote]:pl-6 [&>blockquote]:my-8 [&>blockquote]:italic"
      element :related, "mt-16 border-t pt-10"
      element :related_heading, "mb-6 text-lg font-semibold"
      element :related_link, "flex w-full items-center gap-4 rounded-lg p-3 text-left transition-colors hover:bg-muted cursor-pointer"
      element :related_cover, "h-16 w-16 shrink-0 overflow-hidden rounded-lg"
      element :related_excerpt, "mt-1 line-clamp-1 text-sm text-muted-foreground"
    end
  end
end
