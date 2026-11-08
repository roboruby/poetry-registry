# frozen_string_literal: true

module Community
  module AssistantUiQuote
    # Style dictionary: the message's quote block, the floating toolbar on
    # the popover surface with its Quote button, and the composer preview
    # on a muted wash with its dismiss button, as the original's tokens.
    class Style < Poetry::Core::Style
      base "flex " \
           "data-[piece=block]:mb-2 data-[piece=block]:items-start data-[piece=block]:gap-1.5 " \
           "data-[piece=toolbar]:fixed data-[piece=toolbar]:top-0 data-[piece=toolbar]:left-0 data-[piece=toolbar]:z-50 " \
           "data-[piece=toolbar]:items-center data-[piece=toolbar]:gap-1 data-[piece=toolbar]:rounded-lg " \
           "data-[piece=toolbar]:border data-[piece=toolbar]:bg-popover data-[piece=toolbar]:p-1 " \
           "data-[piece=composer]:mx-3 data-[piece=composer]:mt-2 data-[piece=composer]:items-start " \
           "data-[piece=composer]:gap-2 data-[piece=composer]:rounded-lg data-[piece=composer]:bg-muted/60 " \
           "data-[piece=composer]:px-3 data-[piece=composer]:py-2"

      element :block_icon, "mt-0.5 size-3 shrink-0 text-muted-foreground/60"
      element :block_text, "line-clamp-2 min-w-0 text-sm italic text-muted-foreground/80"
      element :button, "h-auto! gap-1.5! rounded-md! px-2.5! py-1! font-normal! text-popover-foreground! hover:bg-accent!"
      element :button_icon, "size-3.5"
      element :composer_icon, "mt-0.5 size-3.5 shrink-0 text-muted-foreground/70"
      element :composer_text, "line-clamp-2 min-w-0 flex-1 text-sm text-muted-foreground"
      element :dismiss, "size-auto! shrink-0 rounded-sm! p-0.5! text-muted-foreground/70! hover:bg-accent! hover:text-foreground!"
      element :dismiss_icon, "size-3.5"
    end
  end
end
