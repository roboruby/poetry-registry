# frozen_string_literal: true

module Community
  module CultUiCodeBlock
    # The code block's classes: a muted frame inset by 2 px round the tab
    # bar and a lighter code panel, and the Copy button floating over the
    # code at 70% until the block is hovered. The tab bar, the underline
    # and the slide are the item's stylesheet, over Poetry's Tabs.
    class Style < Poetry::Core::Style
      base "cult-ui-code-block group/cult-ui-code-block relative w-full min-w-0 overflow-hidden rounded-2xl border " \
           "bg-muted/50 p-0.5 text-foreground"

      element :tabs, "min-w-0 gap-0"
      element :block, "border-0 bg-background dark:bg-background/50"
      element :block_tabbed, "rounded-none rounded-b-2xl"
      element :block_single, "rounded-2xl"
      element :content, "p-4"

      element :copy, "h-auto gap-1.5 rounded-lg border border-border/50 bg-background/80 px-2 py-1.5 text-xs font-medium " \
                     "text-muted-foreground opacity-70 ring-0 backdrop-blur-sm transition-all duration-150 " \
                     "group-hover/cult-ui-code-block:opacity-100 hover:bg-accent hover:text-foreground " \
                     "focus-visible:opacity-100 focus-visible:ring-2 focus-visible:ring-ring/50 active:scale-95 " \
                     "dark:hover:bg-accent"
      element :icons, "relative block size-3.5 shrink-0"
      element :copy_icon, "absolute inset-0 size-full transition-[opacity,scale,rotate] duration-200 ease-in-out " \
                          "group-data-copied/cult-ui-code-block:scale-0 group-data-copied/cult-ui-code-block:rotate-90 " \
                          "group-data-copied/cult-ui-code-block:opacity-0"
      element :check_icon, "absolute inset-0 size-full -rotate-90 scale-0 opacity-0 transition-[opacity,scale,rotate] " \
                           "duration-200 ease-in-out group-data-copied/cult-ui-code-block:rotate-0 " \
                           "group-data-copied/cult-ui-code-block:scale-100 group-data-copied/cult-ui-code-block:opacity-100"
      element :copy_text, "group-data-copied/cult-ui-code-block:hidden"
      element :copied_text, "hidden group-data-copied/cult-ui-code-block:inline"
    end
  end
end
