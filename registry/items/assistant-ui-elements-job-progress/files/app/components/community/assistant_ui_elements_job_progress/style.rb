# frozen_string_literal: true

module Community
  module AssistantUiElementsJobProgress
    # The original's card, header, bar and stage classes, with its colours
    # mapped to the theme's tokens.
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} flex w-full max-w-sm flex-col gap-3 rounded-2xl p-4"

      element :header, "flex items-center gap-2.5"
      element :icon_warning, "size-3.5 shrink-0 text-warning"
      element :icon_destructive, "size-3.5 shrink-0 text-destructive"
      element :icon_muted, "size-3.5 shrink-0 text-muted-foreground"
      element :icon_success, "size-3.5 shrink-0 text-success"
      element :icon_running, "size-3.5 shrink-0 text-muted-foreground animate-spin motion-reduce:animate-none"
      element :title, "min-w-0 flex-1 truncate text-[13.5px] font-medium"
      element :meta, "text-muted-foreground shrink-0 tabular-nums"
      element :form, "shrink-0"
      element :cancel, "#{Community::AssistantUiElementsSurfacesHelper::GHOST_BUTTON} size-6 shrink-0"
      element :cancel_icon, "size-3.5"
      element :bar, "bg-foreground/[0.06] inset-ring inset-ring-border h-1 w-full overflow-hidden rounded-full forced-colors:border"
      element :fill, "block h-full rounded-full transition-[width] duration-500 ease-out forced-color-adjust-none motion-reduce:transition-none"
      element :fill_success, "bg-success"
      element :fill_warning, "bg-warning"
      element :fill_destructive, "bg-destructive"
      element :fill_cancelled, "bg-foreground/20"
      element :fill_live, "bg-chart-2"
      element :stages, "flex flex-col gap-0.5"
      element :stage_row, "flex flex-wrap gap-x-3 gap-y-1"
      element :stage_current, "text-foreground/90"
      element :stage_other, "text-muted-foreground"
      element :description, "text-muted-foreground text-xs leading-4 break-words"
      element :summary, "text-foreground/60 text-[13px] leading-snug break-words"
    end
  end
end
