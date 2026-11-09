# frozen_string_literal: true

module Community
  module AssistantUiElementsScrollAnchor
    # Style dictionary: the original's panel, viewport, row, fade and pill
    # classes, with the surfaces module's PAPER, FIELD and FLOATING by full name.
    class Style < Poetry::Core::Style
      SURFACES = Community::AssistantUiElementsSurfacesHelper unless const_defined?(:SURFACES, false)

      base "#{SURFACES::PAPER} community-assistant-ui-elements-scroll-anchor relative h-64 w-full max-w-sm overflow-hidden rounded-2xl"

      element :viewport, "flex h-full flex-col gap-2.5 overflow-y-hidden scroll-smooth p-4"
      element :message_user, "community-assistant-ui-elements-scroll-anchor-message max-w-[85%] text-xs leading-relaxed " \
                             "#{SURFACES::FIELD} self-end rounded-2xl px-3 py-1.5"
      element :message_assistant, "community-assistant-ui-elements-scroll-anchor-message max-w-[85%] text-xs leading-relaxed " \
                                  "text-muted-foreground self-start"
      element :fade, "from-background dark:from-popover pointer-events-none absolute inset-x-0 top-0 h-6 bg-gradient-to-b to-transparent"
      element :jump, "#{SURFACES::FLOATING} community-assistant-ui-elements-scroll-anchor-jump absolute inset-x-0 bottom-3 mx-auto " \
                     "flex w-fit items-center gap-1.5 rounded-full px-3.5 py-1.5 text-xs transition-transform duration-200 hover:-translate-y-px"
      element :icon, "size-3 shrink-0 opacity-60"
    end
  end
end
