# frozen_string_literal: true

module Community
  module AssistantUiElementsPermissionGrant
    # The original's classes over the shared surfaces.
    class Style < Poetry::Core::Style
      S = Community::AssistantUiElementsSurfacesHelper
      GHOST = "text-muted-foreground hover:bg-foreground/[0.06] hover:text-foreground/90 h-8 rounded-full px-3 text-xs font-medium " \
              "transition-[background-color,color,scale] duration-150 active:scale-[0.96]"

      base "#{S::PAPER} flex w-full max-w-sm flex-col gap-3.5 rounded-[20px] p-4"

      element :header, "flex items-center gap-2.5"
      element :tile, "bg-foreground/[0.05] text-muted-foreground flex size-7 shrink-0 items-center justify-center rounded-lg"
      element :icon, "size-3.5 shrink-0"
      element :heading, "flex min-w-0 flex-1 flex-col"
      element :capability, "truncate text-[13.5px] font-medium"
      element :requester, "text-muted-foreground truncate text-xs"
      element :reach, "flex flex-col gap-1"
      element :reach_label, "#{S::MONO} text-muted-foreground"
      element :reach_item, "text-foreground/60 flex items-baseline gap-2 text-xs"
      element :dot, "bg-foreground/20 size-1 shrink-0 rounded-full"
      element :actions, "flex h-8 items-center justify-end gap-2"
      element :form, "contents"
      element :ghost_button, GHOST
      element :always_button, "#{S::INK_BUTTON} flex h-8 items-center rounded-full px-3 text-xs font-medium"
      element :chip, "community-assistant-ui-elements-permission-grant-chip #{S::FIELD} #{S::MONO} text-muted-foreground rounded-full px-2.5 py-1.5 outline-hidden"
    end
  end
end
