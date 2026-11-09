# frozen_string_literal: true

module Community
  module AssistantUiElementsMessageActions
    # The original's classes. Its state classes (copied, pressed,
    # regenerating) key here on the root's data-copied / data-regenerating
    # and each button's aria-pressed, so the controller flips an attribute
    # and never moves a class. The copied variants spell out the surfaces
    # helper's ICON_SWAP_OUT and ICON_SWAP_IN, so Tailwind sees them.
    class Style < Poetry::Core::Style
      base "group/message-actions flex items-center gap-1"

      element :form, "contents"
      element :button, "#{Community::AssistantUiElementsSurfacesHelper::GHOST_BUTTON} size-7 " \
                       "aria-pressed:bg-foreground/[0.06] aria-pressed:text-foreground/90 dark:aria-pressed:bg-foreground/[0.09] " \
                       "disabled:pointer-events-none disabled:opacity-50"
      element :copy, "#{Community::AssistantUiElementsSurfacesHelper::GHOST_BUTTON.sub("flex ", "")} size-7 grid place-items-center " \
                     "group-data-[copied=true]/message-actions:text-success"
      element :icon, "size-3.5 shrink-0"
      element :copy_icon, "#{Community::AssistantUiElementsSurfacesHelper::ICON_SWAP} size-3.5 shrink-0 " \
                          "#{Community::AssistantUiElementsSurfacesHelper::ICON_SWAP_IN} " \
                          "group-data-[copied=true]/message-actions:scale-[0.25] group-data-[copied=true]/message-actions:opacity-0 " \
                          "group-data-[copied=true]/message-actions:blur-[4px]"
      element :check_icon, "#{Community::AssistantUiElementsSurfacesHelper::ICON_SWAP} size-3.5 shrink-0 " \
                           "#{Community::AssistantUiElementsSurfacesHelper::ICON_SWAP_OUT} " \
                           "group-data-[copied=true]/message-actions:scale-100 group-data-[copied=true]/message-actions:opacity-100 " \
                           "group-data-[copied=true]/message-actions:blur-none"
      element :regenerate_icon, "size-3.5 shrink-0 group-data-[regenerating=true]/message-actions:motion-safe:animate-spin"
    end
  end
end
