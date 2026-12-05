# frozen_string_literal: true

module Community
  module AssistantUiElementsMessagePair
    # Style dictionary: the original's classes, with the surfaces module's
    # PAPER and GHOST_BUTTON by full name. :paragraph overrides the composed
    # streaming text's own min-height, width cap and text-pretty.
    class Style < Poetry::Core::Style
      SURFACES = Community::AssistantUiElementsSurfacesHelper unless const_defined?(:SURFACES, false)

      base "flex w-full max-w-sm flex-col gap-5"

      element :user, ""
      element :user_bubble, "max-w-[85%] self-end text-sm #{SURFACES::PAPER} rounded-2xl px-3.5 py-2"
      element :user_flat, "max-w-[85%] self-end text-sm text-foreground/90 text-end"
      element :assistant, "group/message focus-visible:ring-foreground/20 flex flex-col items-start rounded-lg outline-none focus-visible:ring-1"
      element :paragraph, "min-h-[4.25rem] max-w-none text-wrap"
      element :actions, "flex min-h-8 items-center gap-1 pt-1 opacity-0 transition-opacity group-focus-within/message:opacity-100 " \
                        "group-hover/message:opacity-100 motion-reduce:transition-none"
      element :copy, "#{SURFACES::GHOST_BUTTON} size-7"
      element :regenerate, "#{SURFACES::GHOST_BUTTON} size-7"
      element :icon, "size-3.5 shrink-0"
    end
  end
end
