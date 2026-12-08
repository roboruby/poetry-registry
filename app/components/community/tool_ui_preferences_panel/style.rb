# frozen_string_literal: true

module Community
  module ToolUiPreferencesPanel
    # Style dictionary for the preferences panel: a rounded bordered card
    # of separated rows under a title, pill toggles, and pill action
    # buttons that stack full width in a narrow container.
    class Style < Poetry::Core::Style
      base "@container/preferences-panel flex w-full max-w-md min-w-0 flex-col gap-3 text-foreground"

      element :card, "flex w-full flex-col overflow-hidden rounded-2xl border bg-card shadow-xs"
      element :receipt_card, "flex w-full flex-col overflow-hidden rounded-2xl border bg-card/60 opacity-95 shadow-xs"
      element :header, "flex items-center justify-between gap-3 px-5 py-4"
      element :title, "text-base leading-none font-semibold"
      element :saved, "flex items-center gap-1.5 text-xs font-medium text-success"
      element :failed, "flex items-center gap-1.5 text-xs font-medium text-destructive"
      element :body, "flex flex-col gap-4 px-5"
      element :body_titled, "py-6"
      element :body_bare, "py-2"
      element :fieldset, "flex min-w-0 flex-col"
      element :legend, "pb-1 text-xs tracking-widest text-muted-foreground uppercase"
      element :list, "flex flex-col"
      element :separator, "my-1"
      element :row, "flex items-start justify-between gap-4"
      element :row_pad, "py-3"
      element :row_flush, "pt-0 pb-3"
      element :row_stack, "flex-col gap-3 @sm/preferences-panel:flex-row @sm/preferences-panel:gap-4"
      element :text, "flex flex-col gap-1"
      element :label, "leading-6 font-medium text-pretty"
      element :receipt_label, "text-sm leading-6 font-medium text-pretty"
      element :description, "text-sm font-normal text-pretty text-muted-foreground"
      element :row_error, "text-sm font-normal text-pretty text-destructive"
      element :control, "flex shrink-0"
      element :value, "flex shrink-0 items-center gap-2"
      element :value_text, "text-sm font-medium text-muted-foreground"
      element :value_ok, "size-3.5 text-success"
      element :value_error, "size-3.5 text-destructive"
      element :toggles, "gap-1"
      element :toggle, "rounded-full! px-3 py-1.5 text-sm"
      element :select, "w-[180px]"
      element :actions, "@container/actions"
      element :buttons, "flex flex-col gap-3 @sm/actions:flex-row @sm/actions:flex-wrap @sm/actions:items-center @sm/actions:gap-2"
      element :align_left, "@sm/actions:justify-start"
      element :align_center, "@sm/actions:justify-center"
      element :align_right, "@sm/actions:justify-end"
      element :button, "min-h-11 w-full justify-center rounded-full px-4! text-base @sm/actions:min-h-0 @sm/actions:w-auto @sm/actions:px-3 @sm/actions:py-2 @sm/actions:text-sm"
      # The original's spinner, shown while the button's action runs.
      element :spinner, "hidden size-4 motion-safe:animate-spin group-data-loading/button:block"
    end
  end
end
