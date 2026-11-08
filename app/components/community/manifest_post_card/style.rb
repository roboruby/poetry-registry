# frozen_string_literal: true

module Community
  module ManifestPostCard
    # Style dictionary for the post card: a bordered rounded card whose
    # layout, spacing and type size change with the variant.
    class Style < Poetry::Core::Style
      base "block min-w-0"

      element :default_card, "flex h-full flex-col overflow-hidden rounded-lg border bg-card"
      element :compact_card, "flex h-full flex-col justify-between rounded-lg border bg-card p-3"
      element :horizontal_card, "flex flex-col gap-4 rounded-lg border bg-card p-3 sm:flex-row"
      element :covered_card, "relative overflow-hidden rounded-lg border"

      element :hero, "aspect-video overflow-hidden"
      element :hero_img, "h-full w-full object-cover transition-transform hover:scale-105 motion-reduce:transition-none"
      element :thumb, "aspect-video shrink-0 overflow-hidden rounded-md sm:aspect-square sm:h-24 sm:w-24"
      element :thumb_img, "h-full w-full object-cover"

      element :body, "flex flex-1 flex-col justify-between"
      element :body_default, "p-4"

      element :category, "mb-0.5 text-[10px] font-medium uppercase tracking-wide text-muted-foreground"
      element :category_default, "mb-1"
      element :title, "line-clamp-2 text-sm font-medium"
      element :title_default, "line-clamp-2 font-medium"
      element :title_horizontal, "line-clamp-2 text-sm font-medium leading-tight"
      element :excerpt, "mt-1 line-clamp-2 text-xs text-muted-foreground"
      element :excerpt_default, "mt-2 line-clamp-2 text-sm text-muted-foreground"
      element :tags, "mt-1.5 flex flex-wrap gap-1"
      element :tags_default, "mt-2 flex flex-wrap gap-1"
      element :tag, "rounded-full bg-muted px-2 py-0.5 text-xs text-muted-foreground"

      element :footer, "mt-3 flex flex-col gap-2 sm:flex-row sm:items-center sm:justify-between"
      element :footer_default, "mt-4 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between"
      element :meta, "flex items-center gap-2"
      element :meta_horizontal, "flex items-center gap-2 text-xs text-muted-foreground"
      element :avatar_sm, "size-5 rounded-full"
      element :avatar_xs, "size-4 rounded-full"
      element :avatar_md, "size-6 rounded-full"
      element :date, "text-xs text-muted-foreground"
      element :byline, "text-xs"
      element :byline_name, "font-medium"
      element :byline_date, "text-muted-foreground"
      element :action, "w-full sm:w-auto"

      element :cover_box, "min-h-[280px] w-full sm:aspect-[16/9] sm:min-h-0"
      element :cover_img, "absolute inset-0 h-full w-full object-cover"
      element :cover_empty, "absolute inset-0 h-full w-full bg-muted"
      element :shade, "absolute inset-0 bg-black/60"
      element :overlay, "absolute inset-0 flex flex-col justify-end p-4 text-white"
      element :cover_category, "text-[10px] font-medium uppercase tracking-wide text-white/70"
      element :cover_title, "mt-1 text-lg font-semibold leading-tight"
      element :cover_excerpt, "mt-1 line-clamp-2 text-sm text-white/80"
      element :cover_tags, "mt-2 flex flex-wrap gap-1"
      element :cover_tag, "rounded-md bg-white/20 px-2 py-0.5 text-xs"
      element :cover_footer, "mt-3 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between"
      element :cover_avatar, "size-6 rounded-full ring-1 ring-white/30"
      element :cover_date, "text-white/60"
    end
  end
end
