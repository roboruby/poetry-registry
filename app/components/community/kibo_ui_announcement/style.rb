# frozen_string_literal: true

module Community
  module KiboUiAnnouncement
    # Style dictionary for the announcement. The root's classes go to the
    # composed Badge and win over the theme's badge rules: a full pill as
    # tall as its tag (some themes fix a badge at 20px), wider padding and
    # gap, a small shadow that deepens on hover. The page's background fills
    # the variants that draw none of their own.
    class Style < Poetry::Core::Style
      base "h-auto max-w-full gap-2 rounded-full px-3 py-0.5 font-medium shadow-sm transition-all hover:shadow-md"

      variant :variant, {
        outline: "bg-background",
        ghost: "bg-background",
        link: "bg-background",
        default: "",
        secondary: "",
        destructive: "",
        success: "",
        warning: "",
        info: ""
      }
      variant :themed, { true => "border-foreground/5", false => "" }

      element :tag, "-ml-2.5 shrink-0 truncate rounded-full bg-foreground/5 px-2.5 py-1"
      element :tag_themed, "bg-background/60"
      element :title, "flex items-center gap-1 truncate py-1"
    end
  end
end
