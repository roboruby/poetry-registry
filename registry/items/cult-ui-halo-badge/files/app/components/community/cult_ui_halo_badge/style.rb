# frozen_string_literal: true

module Community
  module CultUiHaloBadge
    # Style dictionary for the badge. The layout, the token borders and the
    # type are classes here; the rim's colours and travel, the fills, the
    # border tints, the shadow values and the dot's pulse are in the item's
    # stylesheet, which reads the state from the root's hover.
    class Style < Poetry::Core::Style
      base "relative inline-flex max-w-full items-center self-center leading-none"

      # The ambient underglow: two radial ramps clipped to the pill.
      element :underglow, "pointer-events-none absolute inset-0 z-0 overflow-hidden rounded-full"
      element :underglow_layers, "absolute inset-0 opacity-50"
      element :underglow_warm, "absolute inset-0 blur-2xl"
      element :underglow_cool, "absolute inset-0 opacity-70 blur-xl dark:opacity-50"

      # The 1px frame the rim shows through, and the rim's three blobs in
      # its bottom half, clipped to the pill.
      element :frame, "relative z-[1] inline-flex items-center justify-center rounded-full p-px text-[0] leading-none"
      element :rim, "pointer-events-none absolute inset-0 z-0 overflow-hidden rounded-full"
      element :glow, "absolute inset-x-0 bottom-0 h-1/2"
      element :blob_primary, "absolute -bottom-2 h-10 w-28 blur-xl"
      element :blob_secondary, "absolute -bottom-1.5 h-8 w-20 blur-lg"
      element :blob_tertiary, "absolute -bottom-1 h-6 w-16 blur-md"

      # The frosted surface over the rim.
      element :surface, "relative z-[1] flex w-fit shrink-0 items-center justify-center gap-1 overflow-hidden " \
                        "whitespace-nowrap rounded-full border border-(color:--cult-ui-halo-badge-border) dark:border-border/80 " \
                        "px-2 font-medium text-[0.625rem] leading-none tracking-tight antialiased outline-none " \
                        "shadow-(--cult-ui-halo-badge-shadow) " \
                        "transition-[background-color,backdrop-filter,border-color,box-shadow,transform] duration-200 " \
                        "ease-[cubic-bezier(0.2,0,0,1)] has-data-[icon=inline-end]:pr-1.5 has-data-[icon=inline-start]:pl-1.5 " \
                        "[&>svg]:pointer-events-none [&>svg]:size-2.5"
      element :surface_interactive, "touch-manipulation hover:border-ring/50 hover:shadow-(--cult-ui-halo-badge-shadow-lit) " \
                                    "dark:hover:border-ring/60"
      element :surface_press, "active:scale-[0.96] motion-reduce:active:scale-100"
      element :surface_translucent, "backdrop-blur-xl backdrop-saturate-150"

      # shape: (a single digit is a circle, more digits keep a minimum width)
      element :surface_shape_label, "h-5 px-2"
      element :surface_shape_circle, "size-5 px-0"
      element :surface_shape_count, "h-5 min-w-5 px-1.5"

      # variant: the label colour of each chromed variant
      element :surface_variant_default, "text-primary"
      element :surface_variant_secondary, "text-muted-foreground"
      element :surface_variant_destructive, "text-destructive"
      element :surface_variant_outline, "text-foreground"

      element :body, "inline-flex items-center leading-none"
      element :body_tabular, "tabular-nums tracking-tight"
      element :body_live, "min-w-[1ch]"
      element :dot, "size-1.5 shrink-0 translate-y-[0.5px] self-center rounded-full bg-current opacity-90"

      # The plain badge ghost and link render as.
      element :plain, "relative border-transparent"
    end
  end
end
