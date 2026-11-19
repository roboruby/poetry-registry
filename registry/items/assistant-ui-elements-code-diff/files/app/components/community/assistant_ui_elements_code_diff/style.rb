# frozen_string_literal: true

module Community
  module AssistantUiElementsCodeDiff
    # Style dictionary: the paper card, header, scroller and tinted rows.
    class Style < Poetry::Core::Style
      SURFACES = Community::AssistantUiElementsSurfacesHelper

      base "#{SURFACES::PAPER} w-full min-w-0 max-w-md overflow-hidden rounded-2xl font-mono text-xs"

      element :header, "flex items-center justify-between gap-3 px-4 pt-3 pb-2"
      element :filename, "min-w-0 truncate text-foreground/90"
      element :counts, "#{SURFACES::MONO} shrink-0 tabular-nums"
      element :scroll, SURFACES::CODE_SCROLL
      element :surface, SURFACES::CODE_SURFACE
      element :row, "flex px-4 py-0.5 leading-relaxed whitespace-pre fill-mode-both animate-[community-assistant-ui-elements-code-diff-fade-in_300ms_both] motion-reduce:animate-none"
      element :row_context, "text-muted-foreground"
      element :row_added, "bg-success/10 text-success"
      element :row_removed, "bg-destructive/10 text-[oklch(from_var(--destructive)_calc(l*0.85)_c_h)] dark:text-destructive"
      element :gutter, "w-4 shrink-0 select-none"
      element :text, ""
    end
  end
end
