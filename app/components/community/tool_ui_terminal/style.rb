# frozen_string_literal: true

module Community
  module ToolUiTerminal
    # Style dictionary: a bordered card, a header line under a rule, the
    # output in monospace capped at 200px under a fade while collapsed,
    # and a full-width toggle under a rule.
    class Style < Poetry::Core::Style
      base "@container flex w-full min-w-80 flex-col gap-3"

      element :card, "overflow-hidden rounded-lg border border-border bg-card shadow-xs"
      element :header, "flex items-center justify-between border-b bg-card px-4 py-2"
      element :heading, "flex items-center gap-2 overflow-hidden"
      element :icon, "size-4 shrink-0 text-muted-foreground"
      element :command, "truncate font-mono text-xs text-foreground"
      element :cwd, "text-muted-foreground"
      element :meta, "flex items-center gap-3"
      element :duration, "font-mono text-sm tabular-nums text-muted-foreground"
      element :exit_code, "font-mono text-sm tabular-nums text-muted-foreground data-failed:text-destructive"
      # The original's copy button is 28px square (h-7 w-7 p-0), which sets
      # the header's height.
      element :copy, "size-7 p-0 text-muted-foreground"
      element :copy_icon, "in-data-[copied=true]:hidden"
      element :check_icon, "hidden text-success in-data-[copied=true]:inline-block"
      element :output, "relative font-mono text-sm in-data-[collapsed=true]:max-h-[200px] in-data-[collapsed=true]:overflow-hidden"
      element :scroller, "overflow-x-auto p-4"
      element :stdout, "whitespace-pre text-foreground"
      element :stderr, "mt-2 whitespace-pre text-destructive"
      element :truncated, "mt-2 text-xs italic text-muted-foreground"
      element :fade, "pointer-events-none absolute inset-x-0 bottom-0 hidden h-16 bg-gradient-to-t from-card to-transparent " \
                     "in-data-[collapsed=true]:block"
      element :toggle, "w-full rounded-none border-t font-normal text-muted-foreground"
      element :expand_label, "inline-flex items-center gap-1 in-data-[collapsed=false]:hidden"
      element :collapse_label, "inline-flex items-center gap-1 in-data-[collapsed=true]:hidden"
      element :empty, "px-4 py-3 font-mono text-sm italic text-muted-foreground"
    end
  end
end
