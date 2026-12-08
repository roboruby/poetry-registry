# frozen_string_literal: true

module Community
  module ToolUiOptionList
    # Style dictionary for the option list: a bordered card of option rows
    # split by separators, pill Clear and Confirm buttons, and a softer
    # receipt card of the confirmed rows.
    class Style < Poetry::Core::Style
      base "contents"

      element :list, "@container/option-list flex w-full min-w-0 max-w-md flex-col gap-3 text-foreground"
      element :listbox, "group/list flex w-full flex-col overflow-hidden rounded-2xl border bg-card px-4 py-1.5 shadow-xs"
      element :separator, "transition-opacity [@media(hover:hover)]:[&:has(+_:hover)]:opacity-0 [@media(hover:hover)]:[.peer:hover+&]:opacity-0"
      element :option, "peer group relative flex min-h-[50px] w-full cursor-pointer select-none items-center py-2 text-left text-base font-medium outline-none @md/option-list:text-sm aria-disabled:pointer-events-none aria-disabled:opacity-50"
      element :highlight, "absolute inset-0 -mx-3 -my-0.5 rounded-xl bg-primary/5 opacity-0 transition-opacity group-hover:opacity-100 group-focus-visible:opacity-100 group-focus-visible:ring-2 group-focus-visible:ring-ring/50"
      element :option_body, "relative flex items-start gap-3"
      element :slot, "flex h-6 items-center"
      element :indicator, "flex size-4 shrink-0 items-center justify-center border-2 border-muted-foreground/50 transition-colors group-aria-selected:border-primary group-aria-selected:bg-primary group-aria-selected:text-primary-foreground"
      element :dot, "hidden size-2 rounded-full bg-current group-aria-selected:block"
      element :tick, "hidden size-3 group-aria-selected:block"
      element :text, "flex flex-col text-left"
      element :label, "leading-6 text-pretty"
      element :description, "text-sm font-normal text-pretty text-muted-foreground"
      element :actions, "@container/actions"
      element :buttons, "flex flex-col gap-3 @sm/actions:flex-row @sm/actions:flex-wrap @sm/actions:items-center @sm/actions:gap-2"
      element :align_left, "@sm/actions:justify-start"
      element :align_center, "@sm/actions:justify-center"
      element :align_right, "@sm/actions:justify-end"
      element :button, "min-h-11 w-full justify-center rounded-full px-4! text-base @sm/actions:min-h-0 @sm/actions:w-auto @sm/actions:px-3 @sm/actions:py-2 @sm/actions:text-sm " \
                       "data-confirming:ring-2 data-confirming:ring-destructive data-confirming:ring-offset-2 data-confirming:ring-offset-background " \
                       "motion-safe:data-confirming:animate-pulse"
      # The original's spinner, its icon and its shortcut key: the spinner
      # takes the icon's place and hides the key while the action runs.
      element :spinner, "hidden size-4 motion-safe:animate-spin group-data-loading/button:block"
      element :button_icon, "size-4 group-data-loading/button:hidden"
      # Its own text colour, so it reads on a filled button.
      element :kbd, "ml-2.5 hidden rounded-lg border border-border bg-muted px-2 py-0.5 font-mono text-xs font-medium text-foreground sm:inline-block " \
                    "group-data-loading/button:hidden"
      element :receipt, "@container/option-list flex w-full min-w-0 max-w-md flex-col text-foreground motion-safe:animate-[community-tool-ui-option-list-in_300ms_cubic-bezier(0.16,1,0.3,1)_both]"
      element :receipt_panel, "flex w-full flex-col overflow-hidden rounded-2xl border bg-card/60 px-5 py-2.5 shadow-xs"
      element :receipt_row, "flex items-start gap-3 py-1"
      element :receipt_label, "text-base font-medium leading-6 text-pretty @md/option-list:text-sm"
    end
  end
end
