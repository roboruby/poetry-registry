# frozen_string_literal: true

module Community
  module ToolUiOrderSummary
    # Style dictionary for the order summary card.
    class Style < Poetry::Core::Style
      # The original's 320px minimum, held only where it fits: on a narrow
      # phone the card takes its container's width rather than overflow it.
      base "flex max-w-md min-w-[min(20rem,100%)] flex-col gap-3"

      element :card, "rounded-lg border text-card-foreground shadow-sm"
      element :body, "space-y-4 p-4"
      element :title, "flex items-center gap-2 text-base font-semibold"
      element :check, "size-5 text-success"
      element :sub, "mt-1 text-sm text-muted-foreground"
      element :items, "space-y-3"
      element :item, "flex gap-3"
      element :thumb, "size-12 shrink-0 rounded-md object-cover"
      element :placeholder, "flex size-12 shrink-0 items-center justify-center rounded-md bg-muted"
      element :package, "size-5 text-muted-foreground"
      element :info, "flex min-w-0 flex-1 flex-col justify-center gap-0.5"
      element :line, "flex items-center justify-between gap-3"
      element :name, "truncate text-sm font-medium"
      element :amount, "truncate text-sm tabular-nums"
      element :detail, "truncate text-sm text-muted-foreground"
      element :list, "flex flex-col gap-2 text-sm"
      element :row, "flex justify-between gap-4"
      element :muted, "text-muted-foreground"
      element :saving, "text-success"
      element :tabular, "tabular-nums"
    end
  end
end
