# frozen_string_literal: true

module Community
  module ToolUiApprovalCard
    # Style dictionary for the approval card: a bordered question card with
    # an icon well, details and pill buttons, and a one-line receipt.
    class Style < Poetry::Core::Style
      base "contents"

      element :wrap, "flex w-full min-w-64 max-w-md flex-col text-foreground motion-safe:animate-in motion-safe:fade-in motion-safe:blur-in-sm motion-safe:zoom-in-95 motion-safe:duration-300 motion-safe:ease-[cubic-bezier(0.16,1,0.3,1)] motion-safe:fill-mode-both"
      element :card, "flex w-full min-w-64 max-w-md flex-col gap-3 text-foreground"
      element :panel, "flex w-full flex-col gap-4 rounded-2xl border bg-card p-5 shadow-xs"
      element :head, "flex items-start gap-3"
      element :icon_well, "flex size-10 shrink-0 items-center justify-center rounded-xl"
      element :text, "flex flex-1 flex-col gap-1"
      element :title, "text-base font-semibold leading-tight"
      element :description, "text-sm text-muted-foreground"
      element :list, "flex flex-col gap-2 text-sm"
      element :row, "flex justify-between gap-4"
      element :key, "shrink-0 text-muted-foreground"
      element :value, "min-w-0 truncate"
      element :actions, "@container/actions"
      element :buttons, "flex flex-col gap-3 @sm/actions:flex-row @sm/actions:flex-wrap @sm/actions:items-center @sm/actions:justify-end @sm/actions:gap-2"
      element :button, "min-h-11 w-full justify-center rounded-full px-4! text-base @sm/actions:min-h-0 @sm/actions:w-auto @sm/actions:px-3 @sm/actions:py-2 @sm/actions:text-sm"
      element :receipt, "flex w-full items-center gap-3 rounded-2xl border bg-card/60 px-4 py-3 shadow-xs"
      element :receipt_icon, "flex size-8 shrink-0 items-center justify-center rounded-full bg-muted"
      element :receipt_text, "flex flex-col"
      element :receipt_label, "text-sm font-medium"
      element :receipt_title, "text-sm text-muted-foreground"
    end
  end
end
