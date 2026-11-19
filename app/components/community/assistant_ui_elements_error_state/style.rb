# frozen_string_literal: true

module Community
  module AssistantUiElementsErrorState
    # The original's alert and status classes.
    class Style < Poetry::Core::Style
      base "community-assistant-ui-elements-error-state-enter w-full max-w-sm text-sm"

      element :error_view, "flex w-full items-start gap-2.5 rounded-2xl bg-destructive/[0.06] px-4 py-3"
      element :icon, "mt-0.5 size-4 shrink-0 text-destructive/80"
      element :title, "font-medium text-[oklch(from_var(--destructive)_calc(l*0.85)_c_h)] dark:text-destructive"
      element :detail, "mt-0.5 text-[13px] leading-snug text-destructive/60"
      element :form, "ms-auto shrink-0"
      element :retry, "flex items-center gap-1.5 rounded-full px-3 py-1 text-xs font-medium text-[oklch(from_var(--destructive)_calc(l*0.85)_c_h)] dark:text-destructive transition-colors hover:bg-destructive/10 disabled:pointer-events-none disabled:opacity-50"
      element :retry_icon, "size-3 shrink-0"
      element :retrying_view, "flex w-full items-center gap-2.5"
      element :spinner, "size-3.5 shrink-0 animate-spin text-muted-foreground motion-reduce:animate-none"
      element :shimmer, "relative inline-block text-muted-foreground"
    end
  end
end
