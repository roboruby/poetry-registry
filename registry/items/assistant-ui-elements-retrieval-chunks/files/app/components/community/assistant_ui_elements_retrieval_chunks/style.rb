# frozen_string_literal: true

module Community
  module AssistantUiElementsRetrievalChunks
    # The original's classes, with its blue meter fill and emerald score
    # mapped to the theme's chart-2 and success tokens.
    class Style < Poetry::Core::Style
      base "flex w-full max-w-sm flex-col gap-2.5"

      element :query, "#{Community::AssistantUiElementsSurfacesHelper::FIELD} text-foreground/70 inline-flex w-fit items-center gap-1.5 rounded-full px-3.5 py-2 text-xs"
      element :query_icon, "text-muted-foreground size-3 shrink-0"
      element :status, "text-muted-foreground text-xs"
      element :count, "community-assistant-ui-elements-retrieval-chunks-count"
      element :list, "flex min-h-[7rem] flex-col gap-1.5"
      element :chunk, "#{Community::AssistantUiElementsSurfacesHelper::PAPER} community-assistant-ui-elements-retrieval-chunks-chunk flex flex-col gap-1.5 rounded-2xl px-3.5 py-2.5"
      element :row, "flex items-baseline gap-2"
      element :source, "text-foreground/90 min-w-0 flex-1 truncate text-[13px] font-medium"
      element :locator, "text-muted-foreground shrink-0"
      element :text, "text-muted-foreground line-clamp-2 text-xs leading-relaxed"
      element :meter, "bg-foreground/[0.06] inset-ring-border h-[2px] w-full overflow-hidden rounded-full inset-ring forced-colors:outline"
      element :fill, "block h-full rounded-full bg-chart-2/70 transition-[width] duration-500 forced-color-adjust-none motion-reduce:transition-none"
    end
  end
end
