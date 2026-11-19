# frozen_string_literal: true

module Community
  module ManifestStatusBadge
    # Style dictionary for the status badge: a bordered pill, one treatment
    # per status and three sizes.
    class Style < Poetry::Core::Style
      base "inline-flex items-center rounded-full border font-medium " \
           "data-[status=success]:bg-muted data-[status=success]:text-foreground data-[status=success]:border-border " \
           "data-[status=pending]:bg-muted data-[status=pending]:text-muted-foreground data-[status=pending]:border-border " \
           "data-[status=processing]:bg-muted data-[status=processing]:text-foreground data-[status=processing]:border-border " \
           "data-[status=warning]:bg-muted data-[status=warning]:text-foreground data-[status=warning]:border-border " \
           "data-[status=error]:bg-destructive/10 data-[status=error]:text-[oklch(from_var(--destructive)_calc(l*0.85)_c_h)] dark:data-[status=error]:text-destructive data-[status=error]:border-destructive/20 " \
           "data-[status=shipped]:bg-muted data-[status=shipped]:text-foreground data-[status=shipped]:border-border " \
           "data-[status=delivered]:bg-foreground data-[status=delivered]:text-background data-[status=delivered]:border-foreground " \
           "data-[status=cancelled]:bg-muted data-[status=cancelled]:text-muted-foreground data-[status=cancelled]:border-border " \
           "data-[size=sm]:gap-1 data-[size=sm]:px-2 data-[size=sm]:py-0.5 data-[size=sm]:text-xs " \
           "data-[size=md]:gap-1.5 data-[size=md]:px-2.5 data-[size=md]:py-1 data-[size=md]:text-sm " \
           "data-[size=lg]:gap-2 data-[size=lg]:px-3 data-[size=lg]:py-1.5 data-[size=lg]:text-sm"



      element :icon_sm, "size-3"
      element :icon_md, "size-3.5"
      element :icon_lg, "size-4"
      element :spin, "animate-spin motion-reduce:animate-none"
    end
  end
end
