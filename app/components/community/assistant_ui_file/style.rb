# frozen_string_literal: true

module Community
  module AssistantUiFile
    # The original's fileVariants (outline, ghost, muted; sm, default, lg)
    # for the inline row, and the column it uses around a media player.
    class Style < Poetry::Core::Style
      base "inline-flex items-center gap-3 rounded-lg transition-colors"

      variant :variant, outline: "border border-border hover:bg-muted/50", ghost: "hover:bg-muted/50",
                        muted: "bg-muted/50 hover:bg-muted/70"
      variant :size, sm: "px-2.5 py-1.5 text-xs", default: "px-3 py-2 text-sm", lg: "px-4 py-3 text-base"

      element :media_root, "flex w-full max-w-xl flex-col gap-2"
      element :icon, "shrink-0 text-muted-foreground"
      element :icon_svg, "size-5"
      element :body, "flex min-w-0 flex-1 flex-col gap-0.5"
      element :name, "min-w-0 flex-1 truncate font-medium"
      element :size, "shrink-0 text-xs text-muted-foreground"
      element :media_size, "shrink-0 text-[11px] text-muted-foreground"
      element :download, "shrink-0 rounded-md p-1 text-muted-foreground transition-colors hover:bg-accent hover:text-accent-foreground"
      element :download_icon, "size-4"
      element :player, "w-full"
      element :meta, "flex min-w-0 items-center justify-end gap-2 px-1"
    end
  end
end
