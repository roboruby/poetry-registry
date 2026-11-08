# frozen_string_literal: true

module Community
  module ToolUiCodeBlock
    # Style dictionary: a card over Poetry's CodeBlock, the header line
    # under a rule, the collapsed height, and a full-width toggle.
    class Style < Poetry::Core::Style
      base "flex w-full min-w-0 flex-col"

      element :block, "bg-card shadow-xs *:data-[slot=code-block-header]:border-b *:data-[slot=code-block-header]:pb-3"
      element :heading, "flex min-w-0 items-center gap-1"
      element :language, "font-normal text-muted-foreground"
      element :separator, "text-muted-foreground/50"
      element :filename, "truncate text-foreground"
      element :content, "in-data-[collapsed=true]:max-h-[200px] in-data-[collapsed=true]:overflow-y-hidden"
      element :toggle, "w-full font-normal text-muted-foreground"
      element :expand_label, "inline-flex items-center gap-1 in-data-[collapsed=false]:hidden"
      element :collapse_label, "inline-flex items-center gap-2 in-data-[collapsed=true]:hidden"
    end
  end
end
