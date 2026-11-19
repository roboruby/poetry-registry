# frozen_string_literal: true

module Community
  module AssistantUiElementsReviewableDiff
    # The original's card, hunk bar, line and footer classes.
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} flex w-full max-w-md flex-col overflow-hidden rounded-2xl"

      element :header, "flex items-center justify-between px-4 pt-3 pb-2"
      element :filename, "font-mono text-xs"
      element :kept, "text-muted-foreground tabular-nums"
      element :hunks, "flex flex-col"
      element :hunk, "border-foreground/[0.06] border-t transition-opacity duration-300 data-[decision=discarded]:opacity-40"
      element :bar, "flex items-center gap-2 px-4 py-1.5"
      element :range, "text-muted-foreground"
      element :actions, "ms-auto flex items-center gap-1"
      element :form, "contents"
      element :discard, "text-muted-foreground hover:bg-foreground/[0.06] hover:text-foreground/90 flex h-6 items-center gap-1 rounded-full px-2 text-[11px] font-medium transition-[background-color,color,scale] duration-150 active:scale-[0.96]"
      element :keep, "bg-success/12 text-success hover:bg-success/20 flex h-6 items-center gap-1 rounded-full px-2 text-[11px] font-medium transition-[background-color,scale] duration-150 active:scale-[0.96]"
      element :icon, "size-3 shrink-0"
      element :decision, "community-assistant-ui-elements-reviewable-diff-decision text-muted-foreground data-[decision=kept]:text-success"
      element :lines, "pb-1.5 font-mono text-xs"
      element :line, "flex px-4 py-0.5 leading-relaxed whitespace-pre data-[kind=context]:text-muted-foreground data-[kind=added]:bg-success/10 data-[kind=added]:text-success data-[kind=removed]:bg-destructive/10 data-[kind=removed]:text-[oklch(from_var(--destructive)_calc(l*0.85)_c_h)] dark:data-[kind=removed]:text-destructive"
      element :gutter, "w-4 shrink-0 select-none"
      element :footer, "border-foreground/[0.06] flex items-center justify-between border-t px-4 py-2.5"
      element :left, "text-muted-foreground"
      element :apply, "flex h-7 items-center rounded-full px-3 text-xs font-medium disabled:pointer-events-none disabled:opacity-30"
    end
  end
end
