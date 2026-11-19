# frozen_string_literal: true

module Community
  module AssistantUiSources
    # Style dictionary for the source chip: assistant-ui's sourceVariants
    # (eight looks, three sizes), with the link-only hover kept apart from
    # the static span and the colour variants on the theme's status tokens.
    class Style < Poetry::Core::Style
      base "inline-flex items-center justify-center gap-1 rounded-md text-xs font-medium transition-colors " \
           "motion-reduce:transition-none [&_svg]:size-3 [&_svg]:shrink-0"

      variant :variant,
              outline: "border border-input bg-transparent text-muted-foreground",
              secondary: "bg-secondary text-secondary-foreground",
              muted: "bg-muted text-muted-foreground",
              ghost: "bg-transparent text-muted-foreground",
              info: "bg-info/10 text-info dark:bg-info/15",
              warning: "bg-warning/10 text-warning dark:bg-warning/15",
              success: "bg-success/10 text-success dark:bg-success/15",
              destructive: "bg-destructive/10 text-[oklch(from_var(--destructive)_calc(l*0.85)_c_h)] dark:text-destructive dark:bg-destructive/15"
      variant :size, sm: "px-1.5 py-0.5", default: "px-2 py-1", lg: "px-2.5 py-1.5 text-sm"

      element :link, "outline-none focus-visible:border-ring focus-visible:ring-1 focus-visible:ring-ring/50"
      element :static, "cursor-default"
      element :outline_hover, "hover:bg-accent hover:text-accent-foreground"
      element :secondary_hover, "hover:bg-secondary/80"
      element :muted_hover, "hover:bg-muted/80 hover:text-foreground"
      element :ghost_hover, "hover:bg-accent hover:text-accent-foreground"
      element :info_hover, "hover:bg-info/15 dark:hover:bg-info/20"
      element :warning_hover, "hover:bg-warning/15 dark:hover:bg-warning/20"
      element :success_hover, "hover:bg-success/15 dark:hover:bg-success/20"
      element :destructive_hover, "hover:bg-destructive/15 dark:hover:bg-destructive/20"
      element :icon, "size-3 shrink-0 rounded-sm"
      element :icon_fallback, "flex size-3 shrink-0 items-center justify-center rounded-sm bg-muted text-[10px] font-medium"
      element :title, "max-w-37.5 truncate"
      element :document_badge, "outline-none focus-visible:border-ring focus-visible:ring-1 focus-visible:ring-ring/50"
      element :document, "inline-flex items-center gap-1.5"
      element :document_icon, "flex size-3 shrink-0 items-center justify-center text-muted-foreground"
      element :document_svg, "size-3"
    end
  end
end
