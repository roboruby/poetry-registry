# frozen_string_literal: true

module Community
  module ReuiAlert
    # The alert's classes, as the original sets them. The root is a grid
    # with a 12px icon column when an svg is its first child, the title and
    # description in the second column and the action row in the third from
    # sm up (under the text below it). The variants are tinted fills on the
    # status tokens, and invert is the foreground on the background, the
    # accent in dark.
    class Style < Poetry::Core::Style
      base "relative grid w-full grid-cols-[0_1fr] items-center gap-y-0.5 rounded-lg border px-3 py-2.5 text-sm " \
           "has-[>svg]:grid-cols-[calc(var(--spacing)*3)_1fr] has-[>svg]:gap-x-2.5 " \
           "[&>svg:not([class*=size-])]:size-4 " \
           "has-[>[data-slot=reui-alert-title]+[data-slot=reui-alert-description]]:items-start " \
           "has-[>[data-slot=reui-alert-title]+[data-slot=reui-alert-description]]:[&_svg]:translate-y-0.5 " \
           "has-[>[data-slot=reui-alert-title]+[data-slot=reui-alert-description]]:[&_[data-slot=reui-alert-action]]:sm:row-end-3"

      variant :variant, {
        default: "bg-card text-card-foreground",
        destructive: "border-destructive/30 bg-destructive/4 [&>svg]:text-destructive",
        info: "border-info/30 bg-info/4 [&>svg]:text-info",
        success: "border-success/30 bg-success/4 [&>svg]:text-success",
        warning: "border-warning/30 bg-warning/4 [&>svg]:text-warning",
        invert: "border-foreground bg-foreground text-background dark:border-accent dark:bg-accent " \
                "dark:text-accent-foreground [&_[data-slot=reui-alert-description]]:text-background/70 " \
                "dark:[&_[data-slot=reui-alert-description]]:text-accent-foreground/70"
      }

      element :title, "col-start-2 line-clamp-1 min-h-4 font-medium tracking-tight"
      element :description, "col-start-2 grid justify-items-start gap-1 text-sm text-muted-foreground [&_p]:leading-relaxed"
      element :action, "flex gap-1.5 max-sm:col-start-2 max-sm:mt-2 max-sm:justify-start " \
                       "sm:col-start-3 sm:row-start-1 sm:justify-end sm:self-center"
    end
  end
end
