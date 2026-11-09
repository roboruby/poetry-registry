# frozen_string_literal: true

module Community
  module AssistantUiElementsResearchReport
    # PAPER is the surfaces helper's string, inlined here as a class passed to root_attributes is dropped.
    # The original's card, row and marker classes.
    class Style < Poetry::Core::Style
      base "bg-background border border-border/60 dark:bg-popover flex w-full max-w-sm flex-col gap-3 rounded-2xl p-4"

      element :header, "flex flex-col gap-1"
      element :title, "text-[13.5px] font-medium"
      element :summary, "text-muted-foreground tabular-nums"
      element :list, "flex flex-col"
      element :section, "border-foreground/[0.06] flex flex-col gap-1 border-t py-2 first:border-t-0 first:pt-0"
      element :row, "flex items-center gap-2"
      element :marker, "flex size-3.5 shrink-0 items-center justify-center"
      element :check, "text-muted-foreground size-3 shrink-0"
      element :spinner, "size-3 shrink-0 animate-spin motion-reduce:animate-none"
      element :dot, "bg-foreground/15 size-1.5 rounded-full"
      element :heading, "min-w-0 flex-1 truncate text-[13px]"
      element :sources, "text-muted-foreground shrink-0"
      element :preview, "community-assistant-ui-elements-research-report-preview text-muted-foreground ps-5.5 text-xs leading-relaxed"
    end
  end
end
