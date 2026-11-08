# frozen_string_literal: true

module Community
  module ManifestAmountInput
    # Style dictionary for the amount input: a card with the label and
    # stepper on one row (stacked on a phone) and the presets with Confirm
    # under it.
    class Style < Poetry::Core::Style
      base "w-full min-w-0 space-y-3 rounded-md bg-card p-3 text-card-foreground sm:rounded-lg sm:p-2"

      element :amount_row, "flex flex-col gap-2 sm:flex-row sm:items-center sm:justify-between"
      element :label, "text-xs text-muted-foreground sm:text-sm"
      element :stepper, "flex items-center justify-center gap-2"
      element :step_button, "rounded-full shadow-none disabled:cursor-not-allowed"
      element :amount_box, "min-w-24 text-center sm:min-w-28"
      element :display, "cursor-pointer rounded-sm text-xl font-bold outline-none transition-colors hover:text-primary " \
                        "focus-visible:ring-2 focus-visible:ring-ring/50 sm:text-2xl"
      element :editor, "flex items-center justify-center gap-1 [&[hidden]]:hidden"
      element :symbol, "text-xl font-bold text-muted-foreground sm:text-2xl"
      element :input, "w-16 border-b-2 border-primary bg-transparent text-center text-xl font-bold outline-none sm:w-20 sm:text-2xl"
      element :presets_row, "flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between sm:gap-2"
      element :presets, "flex flex-wrap justify-center gap-2 sm:justify-start"
      element :preset, "cursor-pointer rounded-full border border-border px-3 py-1 text-xs outline-none transition-colors " \
                       "hover:bg-muted focus-visible:ring-2 focus-visible:ring-ring/50 sm:text-sm " \
                       "aria-pressed:border-foreground aria-pressed:ring-1 aria-pressed:ring-foreground aria-pressed:hover:bg-transparent"
      element :confirm, "w-full sm:w-auto"
    end
  end
end
