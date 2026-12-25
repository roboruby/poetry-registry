# frozen_string_literal: true

module Community
  module ManifestEventShared
    # Style dictionary for the shared event pieces: the signal pill in the
    # original's geometry with a soft tint of its status token, and the
    # placeholder's muted panel with a centred pin and caption. Popular's
    # pink has no token: its tone is the theme's destructive and info
    # tokens mixed, a pink in the default theme, darkened as text in the
    # light scheme the way the status tokens' text is.
    class Style < Poetry::Core::Style
      element :badge, "inline-flex items-center gap-1 rounded-full px-3 py-1 text-sm font-medium " \
                      "data-[tone=warning]:bg-warning/15 data-[tone=warning]:text-warning " \
                      "data-[tone=popular]:[--manifest-event-shared-popular:color-mix(in_oklch,var(--destructive)_76%,var(--info))] " \
                      "data-[tone=popular]:bg-(--manifest-event-shared-popular)/15 " \
                      "data-[tone=popular]:text-[oklch(from_var(--manifest-event-shared-popular)_calc(l*0.85)_c_h)] " \
                      "dark:data-[tone=popular]:text-(--manifest-event-shared-popular) " \
                      "data-[tone=info]:bg-info/15 data-[tone=info]:text-info " \
                      "data-[tone=destructive]:bg-destructive/15 data-[tone=destructive]:text-[oklch(from_var(--destructive)_calc(l*0.85)_c_h)] dark:data-[tone=destructive]:text-destructive " \
                      "data-[tone=muted]:bg-muted data-[tone=muted]:text-muted-foreground"
      element :placeholder, "flex h-full items-center justify-center bg-muted/30"
      element :placeholder_inner, "flex flex-col items-center gap-2 text-muted-foreground"
      element :placeholder_icon, "size-8"
      element :label, "text-sm"
    end
  end
end
