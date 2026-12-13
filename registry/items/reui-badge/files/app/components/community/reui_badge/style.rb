# frozen_string_literal: true

module Community
  module ReuiBadge
    # Style dictionary for the badge. The classes go to the composed Badge
    # and win over its own and the theme's badge rules: every axis sets its
    # height, padding, type, gap, corner, border, fill and text, so the
    # look holds under every theme. The focus ring sits one pixel out on
    # the page's background, and the border keeps its colour while it
    # shows. overflow-visible lets a control inside show its own ring.
    class Style < Poetry::Core::Style
      base "relative inline-flex w-fit shrink-0 items-center justify-center overflow-visible border " \
           "border-transparent font-medium whitespace-nowrap outline-none transition-shadow " \
           "focus-visible:border-transparent focus-visible:ring-2 focus-visible:ring-ring " \
           "focus-visible:ring-offset-1 focus-visible:ring-offset-background disabled:pointer-events-none " \
           "disabled:opacity-50 [&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*=size-])]:size-3"

      variant :variant, {
        default: "bg-primary text-primary-foreground",
        secondary: "bg-secondary text-secondary-foreground",
        outline: "border-border bg-transparent text-inherit focus-visible:border-border dark:bg-input/32",
        info: "bg-info text-background",
        success: "bg-success text-background",
        warning: "bg-warning text-background",
        destructive: "bg-destructive text-background",
        invert: "bg-foreground text-background dark:bg-accent dark:text-accent-foreground",
        primary_light: "border-primary/10 bg-primary/10 text-primary focus-visible:border-primary/10 " \
                       "dark:border-primary/25 dark:bg-primary/15 dark:focus-visible:border-primary/25",
        warning_light: "border-warning/15 bg-warning/10 text-warning focus-visible:border-warning/15 " \
                       "dark:border-warning/25 dark:bg-warning/15 dark:focus-visible:border-warning/25",
        success_light: "border-success/15 bg-success/10 text-success focus-visible:border-success/15 " \
                       "dark:border-success/25 dark:bg-success/15 dark:focus-visible:border-success/25",
        info_light: "border-info/15 bg-info/10 text-info focus-visible:border-info/15 " \
                    "dark:border-info/25 dark:bg-info/15 dark:focus-visible:border-info/25",
        destructive_light: "border-destructive/15 bg-destructive/10 " \
                           "text-[oklch(from_var(--destructive)_calc(l*0.85)_c_h)] " \
                           "focus-visible:border-destructive/15 dark:border-destructive/25 dark:bg-destructive/15 " \
                           "dark:text-destructive dark:focus-visible:border-destructive/25",
        invert_light: "border-foreground/15 bg-foreground/10 text-foreground focus-visible:border-foreground/15 " \
                      "dark:border-accent/45 dark:bg-accent/35 dark:text-accent-foreground " \
                      "dark:focus-visible:border-accent/45",
        primary_outline: "border-border bg-background text-primary focus-visible:border-border dark:bg-input/30",
        warning_outline: "border-border bg-background text-warning focus-visible:border-border dark:bg-input/30",
        success_outline: "border-border bg-background text-success focus-visible:border-border dark:bg-input/30",
        info_outline: "border-border bg-background text-info focus-visible:border-border dark:bg-input/30",
        destructive_outline: "border-border bg-background text-[oklch(from_var(--destructive)_calc(l*0.85)_c_h)] " \
                             "focus-visible:border-border dark:bg-input/30 dark:text-destructive",
        invert_outline: "border-border bg-background text-background focus-visible:border-border " \
                        "dark:bg-input/30 dark:text-accent-foreground"
      }

      variant :size, {
        xs: "h-4 min-w-4 gap-1 px-1 py-0.25 text-[0.6rem] leading-none",
        sm: "h-4.5 min-w-4.5 gap-1 px-1 py-0.25 text-[0.625rem] leading-none",
        default: "h-5 min-w-5 gap-1 px-1.25 py-0.5 text-xs",
        lg: "h-5.5 min-w-5.5 gap-1 px-1.5 py-0.5 text-xs",
        xl: "h-6 min-w-6 gap-1.5 px-2 py-0.75 text-sm"
      }

      variant :radius, {
        default: "rounded-sm",
        full: "rounded-full"
      }
    end
  end
end
