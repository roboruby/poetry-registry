# frozen_string_literal: true

module Community
  module ToolUiCitation
    # Style dictionary for the citations: bordered cards that darken their
    # border and underline the title on hover, muted chips, a stack of
    # overlapping round favicons, and a quiet list for the overflow.
    class Style < Poetry::Core::Style
      base "isolate"

      variant :variant, {
        default: "flex w-full flex-col gap-4",
        inline: "flex flex-wrap items-center gap-1.5",
        stacked: "inline-flex"
      }

      element :article, "relative w-full max-w-md min-w-0"
      element :card, "group relative isolate flex w-full min-w-0 flex-col gap-2 overflow-hidden rounded-xl border bg-card p-4 " \
                     "text-sm shadow-xs transition-colors duration-150 " \
                     "focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring " \
                     "focus-visible:ring-offset-2"
      element :card_link, "cursor-pointer hover:border-foreground/25"
      element :meta, "flex min-w-0 items-center justify-between gap-1.5 text-xs text-muted-foreground"
      element :source, "flex min-w-0 items-center gap-1.5"
      element :domain, "truncate font-medium"
      element :byline, "shrink-0 opacity-70"
      element :dash, "opacity-60"
      element :external, "size-3.5 shrink-0 opacity-0 transition-opacity group-hover:opacity-100 group-focus-visible:opacity-100"
      element :title, "text-[15px] leading-snug font-medium text-pretty text-foreground"
      element :title_text, "line-clamp-2 group-hover:underline group-hover:decoration-foreground/30 group-hover:underline-offset-2"
      element :snippet, "text-[13px] leading-relaxed text-pretty text-muted-foreground"

      element :icon, "size-3.5 shrink-0 opacity-60"
      element :icon_lg, "size-4 shrink-0 text-muted-foreground"
      element :favicon, "size-3.5 shrink-0 rounded bg-muted object-cover"
      element :favicon_lg, "size-4 shrink-0 rounded bg-muted object-cover"

      element :chip, "inline-flex cursor-pointer items-center gap-1.5 rounded-md bg-muted/60 px-2 py-1 text-sm outline-none " \
                     "transition-colors duration-150 hover:bg-muted focus-visible:ring-2 focus-visible:ring-ring"
      element :chip_domain, "text-muted-foreground"
      element :preview, "w-72 p-0"
      element :preview_body, "flex flex-col gap-2 p-3"
      element :preview_source, "flex items-start gap-2"
      element :preview_domain, "text-xs text-muted-foreground"
      element :preview_title, "text-sm leading-snug font-medium"
      element :preview_snippet, "line-clamp-2 text-xs leading-relaxed text-muted-foreground"

      element :more, "flex w-full items-center justify-center rounded-xl border border-dashed bg-card px-4 py-3 text-sm tabular-nums " \
                     "text-muted-foreground transition-colors duration-150 hover:border-foreground/25 hover:bg-muted/50 " \
                     "focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2"
      element :more_chip, "inline-flex items-center gap-1 rounded-md bg-muted/60 px-2 py-1 text-sm tabular-nums text-muted-foreground " \
                          "transition-colors duration-150 hover:bg-muted focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
      element :panel, "w-80 max-w-[calc(100vw-2rem)] gap-0 p-1"
      element :list, "flex max-h-72 flex-col overflow-y-auto"
      element :item, "group flex w-full items-center gap-2.5 rounded-md px-2 py-2 text-left transition-colors " \
                     "hover:bg-muted focus-visible:bg-muted focus-visible:outline-none"
      element :item_title, "truncate text-sm font-medium group-hover:underline group-hover:decoration-foreground/30 " \
                           "group-hover:underline-offset-2"
      element :item_domain, "truncate text-xs text-muted-foreground"
      element :item_external, "mt-0.5 size-3.5 shrink-0 self-start text-muted-foreground opacity-0 transition-opacity " \
                              "group-hover:opacity-100 group-focus-visible:opacity-100"

      element :stack, "isolate inline-flex cursor-pointer items-center gap-2 rounded-lg bg-muted/40 px-3 py-2 outline-none " \
                      "transition-colors duration-150 hover:bg-muted/70 focus-visible:ring-2 focus-visible:ring-ring"
      element :faces, "flex items-center"
      element :face, "relative flex size-6 items-center justify-center rounded-full border bg-background shadow-xs " \
                     "dark:border-foreground/20 [&:not(:first-child)]:-ml-2"
      element :face_icon, "size-3 text-muted-foreground"
      element :face_img, "size-4.5 rounded-full object-cover"
      element :dots, "text-[10px] font-medium tracking-tight text-muted-foreground"
      element :count, "text-sm tabular-nums text-muted-foreground"
    end
  end
end
