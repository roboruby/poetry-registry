# frozen_string_literal: true

module Community
  module CultUiTimer
    # The timer pill's classes: a rounded-full inline pill in one of four
    # surfaces and three sizes, a clock sized with the pill, and a display
    # in a tabular monospace face. The shadows of the default and outline
    # surfaces are in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "inline-flex items-center rounded-full font-medium transition-all duration-200"

      variant :variant, {
        default: "border border-border bg-background text-foreground",
        outline: "border border-input bg-background text-foreground",
        ghost: "bg-transparent text-foreground",
        destructive: "border border-destructive/20 bg-destructive/10 text-destructive"
      }

      variant :size, {
        sm: "h-6 gap-1.5 px-2 py-1 text-xs",
        md: "h-7 gap-2 px-2.5 py-1.5 text-sm",
        lg: "h-8 gap-2.5 px-3 py-2 text-base"
      }

      element :icon, "inline-flex shrink-0"
      element :icon_sm, "size-3"
      element :icon_md, "size-3.5"
      element :icon_lg, "size-4"
      element :display, "font-mono tracking-tight tabular-nums"
    end
  end
end
