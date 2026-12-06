# frozen_string_literal: true

module Community
  module ToolUiMessageDraft
    # Style dictionary for the message draft: a bordered card with a
    # header table, a clamped body with a fade, and pill actions below.
    class Style < Poetry::Core::Style
      base "flex w-full min-w-64 max-w-lg flex-col gap-3 text-foreground"

      element :card, "flex w-full flex-col gap-3 rounded-2xl border bg-card px-5 pt-3 pb-5 shadow-xs"
      element :subject, "pt-2 text-base font-semibold leading-tight"
      element :fields, "w-full"
      element :field, "text-sm"
      element :label, "w-0 whitespace-nowrap pr-4 pb-1 text-right align-top font-medium text-muted-foreground"
      element :value, "pb-1 align-top"
      element :muted, "text-muted-foreground"
      element :slack, "flex items-center gap-1.5 text-sm font-medium"
      element :logo, "size-4 shrink-0"
      element :members, "ml-auto text-sm font-normal text-muted-foreground"
      element :rule, "-mx-5 h-px bg-border"
      element :body_wrap, "relative"
      element :body, "overflow-hidden text-sm leading-relaxed transition-[max-height] duration-300 ease-in-out motion-reduce:transition-none"
      element :text, "whitespace-pre-wrap pt-1"
      element :fade, "pointer-events-none absolute inset-x-0 bottom-0 h-12 bg-gradient-to-t from-card to-transparent transition-[height] duration-300 ease-in-out motion-reduce:transition-none data-[expanded]:h-0"
      # Stretched across the card, as the original's is, so its label sits centred.
      element :expand, "h-7 gap-1 px-2 text-sm"
      element :chevron, "inline-flex transition-transform motion-reduce:transition-none data-[expanded]:rotate-180"
      element :actions, "@container/actions"
      element :buttons, "flex flex-col gap-3 @sm/actions:flex-row @sm/actions:flex-wrap @sm/actions:items-center @sm/actions:justify-end @sm/actions:gap-2"
      element :button, "min-h-11 w-full justify-center rounded-full px-4! text-base @sm/actions:min-h-0 @sm/actions:w-auto @sm/actions:px-3 @sm/actions:py-2 @sm/actions:text-sm"
      element :sending, "flex items-center justify-end gap-3"
      element :undo, "rounded-full"
      element :status, "flex items-center justify-end gap-2 text-sm"
      element :check, "flex size-6 shrink-0 items-center justify-center rounded-full bg-primary/10 text-primary"
    end
  end
end
