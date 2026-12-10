# frozen_string_literal: true

module Community
  module CultUiCollabToolbar
    # Style dictionary for the toolbar: a pill-cornered surface on the
    # popover token with layered shadows, ghost icon buttons, a hairline
    # divider and ringed overlapping avatars.
    class Style < Poetry::Core::Style
      base "inline-flex items-center gap-1 rounded-xl bg-popover px-2 py-1.5 text-popover-foreground antialiased " \
           "shadow-[0_0_0_1px_rgba(0,0,0,0.06),0_4px_12px_rgba(0,0,0,0.06),0_12px_36px_rgba(0,0,0,0.08)] " \
           "dark:shadow-[0_0_0_1px_rgba(255,255,255,0.12),0_8px_24px_rgba(0,0,0,0.45)]"

      element :group, "flex items-center gap-0.5"
      element :icon, "flex cursor-pointer items-center justify-center rounded-md border-0 bg-transparent p-1.5 text-muted-foreground " \
                     "transition-colors duration-150 ease-out hover:bg-accent hover:text-foreground " \
                     "focus-visible:outline-2 focus-visible:outline-ring"
      element :divider, "h-5 w-px shrink-0 bg-border"
      element :avatars, "flex items-center"
      element :avatar, "relative size-6 shrink-0 overflow-hidden rounded-full border-2 border-background ring-1 ring-foreground/10 not-first:-ml-1"
      element :image, "size-full object-cover"
      element :initials, "flex size-full items-center justify-center bg-muted text-[9px] font-medium text-muted-foreground"
    end
  end
end
