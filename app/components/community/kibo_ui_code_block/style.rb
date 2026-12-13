# frozen_string_literal: true

module Community
  module KiboUiCodeBlock
    # The code block's classes: a rounded, bordered frame; the header on
    # the secondary fill under a rule; a borderless, shadowless language
    # Select in small muted type; and each file's code on the background,
    # 14px on a 20px line with 16px above and below. The lines, their
    # numbers and their tints are the item's stylesheet, over Poetry's
    # CodeBlock.
    class Style < Poetry::Core::Style
      base "kibo-ui-code-block group/kibo-ui-code-block w-full min-w-0 overflow-hidden rounded-md border"

      element :header, "flex flex-row items-center border-b bg-secondary p-1"
      element :files, "flex min-w-0 grow flex-row items-center gap-2"
      element :filename, "flex min-w-0 items-center gap-2 bg-secondary px-4 py-1.5 text-xs text-muted-foreground"
      element :file_icon, "size-4 shrink-0"
      element :file_name, "flex-1 truncate"
      element :select_trigger, "w-fit border-none text-xs text-muted-foreground shadow-none"
      element :copy, "shrink-0"
      element :copy_icon, "size-3.5 text-muted-foreground group-data-copied/kibo-ui-code-block:hidden"
      element :check_icon, "hidden size-3.5 text-muted-foreground group-data-copied/kibo-ui-code-block:block"
      element :block, "rounded-none border-0 bg-background text-sm ring-inset"
      element :content, "py-4 leading-5"
    end
  end
end
