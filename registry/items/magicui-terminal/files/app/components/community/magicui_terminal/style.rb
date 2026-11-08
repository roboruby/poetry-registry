# frozen_string_literal: true

module Community
  module MagicuiTerminal
    # Style dictionary for the terminal: a rounded, bordered window on the
    # background surface, window dots in the destructive, warning and
    # success tokens, and lines in small type that fade in from 5px above.
    class Style < Poetry::Core::Style
      base "z-0 h-full max-h-100 w-full max-w-lg rounded-xl border border-border bg-background"

      element :header, "flex flex-col gap-y-2 border-b border-border p-4"
      element :dots, "flex flex-row gap-x-2"
      element :dot_destructive, "size-2 rounded-full bg-destructive"
      element :dot_warning, "size-2 rounded-full bg-warning"
      element :dot_success, "size-2 rounded-full bg-success"
      element :body, "p-4"
      element :code, "grid gap-y-1 overflow-auto"
      element :typing, "text-sm font-normal tracking-tight"
      element :typing_display, ""
      element :reader, "sr-only"
      element :span, "grid text-sm font-normal tracking-tight transition-[opacity,translate] duration-300 ease-out " \
                     "data-waiting:-translate-y-[5px] data-waiting:opacity-0 motion-reduce:transition-none"
    end
  end
end
