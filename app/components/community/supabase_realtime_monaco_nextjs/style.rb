# frozen_string_literal: true

module Community
  module SupabaseRealtimeMonacoNextjs
    # Style dictionary: the editor fills the root's height; until it is up
    # the shell shows the server's text the way the editor lays it out, a
    # line-number gutter beside unwrapped monospaced lines, scrolling
    # together.
    class Style < Poetry::Core::Style
      base "block w-full min-w-0 overflow-hidden"

      element :island, "size-full"
      element :shell, "absolute inset-0 flex overflow-auto bg-background font-mono text-xs/[18px] text-foreground outline-none " \
                      "focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-inset"
      element :gutter, "sticky left-0 w-16 shrink-0 select-none whitespace-pre bg-background pr-6 text-right text-muted-foreground"
      element :code, "m-0 min-w-0 flex-1 whitespace-pre pl-1 font-mono"
    end
  end
end
