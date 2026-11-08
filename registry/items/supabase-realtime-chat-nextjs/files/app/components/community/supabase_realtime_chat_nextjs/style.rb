# frozen_string_literal: true

module Community
  module SupabaseRealtimeChatNextjs
    # Style dictionary for the chat: a full-height column, a scrolling
    # message area, muted bubbles for others and primary ones for the
    # current user (keyed on the row's data-own), and a bordered form row.
    class Style < Poetry::Core::Style
      base "flex h-full w-full min-w-0 flex-col bg-background text-foreground antialiased"

      element :messages, "min-h-0 flex-1 space-y-4 overflow-y-auto p-4"
      element :empty, "text-center text-sm text-muted-foreground"
      element :list, "space-y-1"
      element :row, "group/message"
      element :item, "mt-2 flex justify-start group-data-[own=true]/message:justify-end"
      element :column, "flex w-fit max-w-[75%] min-w-0 flex-col gap-1 group-data-[own=true]/message:items-end"
      element :header, "flex items-center gap-2 px-3 text-xs group-data-[own=true]/message:flex-row-reverse " \
                       "group-data-[own=true]/message:justify-end"
      element :name, "font-medium"
      element :time, "text-xs text-foreground/50"
      element :bubble, "w-fit rounded-xl bg-muted px-3 py-2 text-sm break-words text-foreground " \
                       "group-data-[own=true]/message:bg-primary group-data-[own=true]/message:text-primary-foreground"
      element :form, "flex w-full gap-2 border-t border-border p-4"
      element :field, "w-full min-w-0 transition-[width] duration-300 data-[ready=true]:w-[calc(100%-36px)] motion-reduce:transition-none"
      element :input, "rounded-full bg-background text-sm"
      element :send, "flex shrink-0"
      element :send_button, "aspect-square rounded-full"
    end
  end
end
