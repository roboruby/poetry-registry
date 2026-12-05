# frozen_string_literal: true

module Community
  module ToolUiProgressTracker
    # Style dictionary for the progress tracker: a card of round status
    # markers on a connector line, with a tinted current row.
    class Style < Poetry::Core::Style
      base "isolate flex w-full min-w-0 max-w-md flex-col gap-3 text-foreground select-none"

      element :receipt, "motion-safe:animate-[community-tool-ui-progress-tracker-enter_300ms_cubic-bezier(0.16,1,0.3,1)_both]"
      element :card, "flex w-full min-w-0 flex-col gap-4 rounded-2xl border bg-card p-5 shadow-xs"
      element :card_receipt, "flex w-full min-w-0 flex-col gap-4 rounded-2xl border bg-card/60 p-5 shadow-xs"
      element :header, "flex items-center justify-between gap-3"
      element :elapsed, "flex items-center gap-1.5 font-mono text-xs text-muted-foreground"
      element :timer, "-mt-px size-3.5"
      element :summary, "flex items-center gap-1.5 text-xs font-medium"
      element :summary_icon, "size-3.5"
      element :tone_success, "text-success"
      element :tone_partial, "text-warning"
      element :tone_failed, "text-destructive"
      element :tone_muted, "text-muted-foreground"
      element :list, "m-0 flex list-none flex-col gap-3 p-0"
      element :list_receipt, "m-0 flex list-none flex-col gap-2 p-0"
      element :step, "relative -mx-2"
      element :step_receipt, "relative -mx-2 flex items-start gap-3 rounded-lg px-2 py-1.5"
      element :connector, "absolute top-6 left-5 h-[calc(100%+0.25rem)] w-px bg-border motion-safe:transition-all motion-safe:duration-300"
      element :connector_receipt, "absolute top-8 left-5 h-[calc(100%+0.5rem)] w-px bg-border"
      element :row, "relative z-10 flex items-start gap-3 rounded-lg px-2 py-1.5 motion-safe:transition-all motion-safe:duration-300"
      element :row_current, "bg-primary/5 backdrop-blur-[2px]"
      element :marker, "relative z-10"
      element :icon_pending, "flex size-6 shrink-0 items-center justify-center rounded-full border border-border bg-card"
      # No halo: the original names a 4px primary shadow, but its colour
      # (hsl() over an oklch token) is invalid, so it draws the arc alone.
      element :icon_in_progress, "flex size-6 shrink-0 items-center justify-center rounded-full border border-border bg-card"
      element :spinner, "size-5 text-primary motion-safe:animate-spin"
      element :icon_completed, "flex size-6 shrink-0 items-center justify-center rounded-full border border-primary bg-primary text-primary-foreground shadow-sm " \
                               "motion-safe:animate-[community-tool-ui-progress-tracker-pop_300ms_ease-out_both]"
      element :icon_failed, "flex size-6 shrink-0 items-center justify-center rounded-full border border-destructive bg-destructive text-white shadow-sm " \
                            "motion-safe:animate-[community-tool-ui-progress-tracker-pop_300ms_ease-out_both]"
      element :glyph, "size-4 stroke-3 motion-safe:animate-[community-tool-ui-progress-tracker-pop_200ms_ease-out_75ms_both]"
      element :body, "flex min-w-0 flex-1 flex-col"
      element :body_receipt, "flex min-w-0 flex-1 flex-col gap-0.5"
      element :label, "text-sm leading-6 font-medium break-words"
      element :label_pending, "text-sm leading-6 font-medium break-words text-muted-foreground"
      element :label_active, "community-tool-ui-progress-tracker-shimmer text-sm leading-6 font-medium break-words text-foreground"
      element :reveal, "grid grid-rows-[0fr] opacity-0 motion-safe:transition-[grid-template-rows,opacity] motion-safe:duration-300 motion-safe:ease-out"
      element :reveal_open, "grid grid-rows-[1fr] opacity-100 motion-safe:transition-[grid-template-rows,opacity] motion-safe:duration-300 motion-safe:ease-out"
      element :description, "block min-w-0 pt-0.5 text-sm break-words text-muted-foreground"
      element :description_receipt, "text-sm break-words text-muted-foreground"
    end
  end
end
