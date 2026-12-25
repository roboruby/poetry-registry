# frozen_string_literal: true

module Community
  module ManifestEventCard
    # Style dictionary for the event card.
    class Style < Poetry::Core::Style
      base "contents"

      card = "cursor-pointer text-card-foreground no-underline outline-none focus-visible:ring-2 focus-visible:ring-ring"
      surface = "bg-card hover:bg-accent/50 transition-colors"

      element :card_default, "#{card} #{surface} flex h-full min-w-0 flex-col overflow-hidden rounded-lg border"
      element :card_compact, "#{card} #{surface} flex h-full min-w-0 flex-col overflow-hidden rounded-lg border"
      element :card_horizontal, "#{card} #{surface} flex min-w-0 gap-4 rounded-xl border p-4"
      element :card_covered, "#{card} relative block min-h-[280px] min-w-0 overflow-hidden rounded-lg border"

      element :banner, "aspect-[16/9] overflow-hidden bg-muted"
      element :thumb, "h-[140px] w-[180px] shrink-0 overflow-hidden rounded-lg bg-muted"
      element :image, "h-full w-full object-cover"
      element :cover_image, "absolute inset-0 h-full w-full object-cover"
      element :scrim, "absolute inset-0 bg-gradient-to-t from-black/80 via-black/40 to-black/20"
      element :cover_body, "absolute inset-0 flex flex-col justify-end p-4 text-white"

      element :body, "flex flex-1 flex-col justify-between p-4"
      element :body_compact, "flex flex-1 flex-col justify-between p-3"
      element :side_body, "flex min-w-0 flex-1 flex-col justify-between"

      element :meta_row, "flex flex-wrap items-center gap-2"
      element :meta_row_default, "mb-1 flex flex-wrap items-center gap-2"
      element :meta_row_compact, "mb-0.5 flex flex-wrap items-center gap-2"
      element :category, "text-[10px] font-medium uppercase tracking-wide text-muted-foreground"
      element :category_cover, "text-[10px] font-medium uppercase tracking-wide text-white/70"

      element :title, "line-clamp-2 font-medium"
      element :title_compact, "line-clamp-2 text-sm font-medium"
      element :title_horizontal, "line-clamp-2 text-base font-semibold leading-tight"
      element :title_cover, "mt-1 text-lg font-semibold leading-tight"

      element :facts, "mt-2 flex flex-wrap items-center gap-x-3 gap-y-1 text-sm text-muted-foreground"
      element :facts_compact, "mt-1 flex flex-wrap items-center gap-x-2 gap-y-0.5 text-xs text-muted-foreground"
      element :facts_cover, "mt-2 flex flex-wrap items-center gap-x-3 gap-y-1 text-sm text-white/80"
      element :fact, "flex items-center gap-1"
      element :lines, "mt-2 space-y-1 text-sm text-muted-foreground"

      element :tags, "mt-2 flex flex-wrap gap-1"
      element :tags_compact, "mt-1.5 flex flex-wrap gap-1"
      element :tag, "rounded-full bg-muted px-2 py-0.5 text-xs text-muted-foreground"
      element :tag_cover, "rounded-md bg-white/20 px-2 py-0.5 text-xs"

      element :foot, "mt-4 flex items-center gap-3"
      element :foot_compact, "mt-3 flex items-center gap-2"
      element :foot_cover, "mt-3 flex items-center gap-3"
      element :price, "font-medium"
      element :price_compact, "text-sm font-medium"
      element :rating, "flex items-center gap-1 text-sm text-muted-foreground"
      element :rating_compact, "flex items-center gap-1 text-xs text-muted-foreground"
      element :rating_cover, "flex items-center gap-1 text-sm text-white/70"

      badge = "inline-flex items-center gap-1 rounded-full border px-2 py-0.5 text-xs font-medium"
      element :badge_warning, "#{badge} border-warning/30 bg-warning/10 text-warning"
      # Popular's pink has no token: the theme's destructive and info tokens
      # mixed, a pink in the default theme, darkened as text in the light
      # scheme the way the status tokens' text is.
      element :badge_popular, "#{badge} [--manifest-event-card-popular:color-mix(in_oklch,var(--destructive)_76%,var(--info))] " \
                              "border-(--manifest-event-card-popular)/30 bg-(--manifest-event-card-popular)/10 " \
                              "text-[oklch(from_var(--manifest-event-card-popular)_calc(l*0.85)_c_h)] dark:text-(--manifest-event-card-popular)"
      element :badge_info, "#{badge} border-info/30 bg-info/10 text-info"
      element :badge_danger, "#{badge} border-destructive/30 bg-destructive/10 text-[oklch(from_var(--destructive)_calc(l*0.85)_c_h)] dark:text-destructive"
      element :badge_muted, "#{badge} border-border bg-muted text-muted-foreground"
    end
  end
end
