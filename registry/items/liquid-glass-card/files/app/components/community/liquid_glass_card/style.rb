# frozen_string_literal: true

module Community
  module LiquidGlassCard
    # Style dictionary for the glass card. Corners are rounded-[28px] unless
    # the caller's class carries its own rounded-* class (the merge lets it
    # replace this one). Clear glass wears its look before the glass draws,
    # which stays without WebGL2: the page's colour at the card's tint, a
    # backdrop blur at the card's frost, more saturated by half, and in the
    # dark scheme a dark grey tint with a hairline. Its text follows the tone
    # the glass ends up. Tinted glass wears only the caller's bg-* class.
    class Style < Poetry::Core::Style
      CLEAR = "border border-transparent bg-background/(--liquid-glass-card-tint) text-foreground " \
              "backdrop-blur-(--liquid-glass-card-blur) backdrop-saturate-150 " \
              "dark:border-foreground/45 dark:bg-muted/(--liquid-glass-card-tint-dark) " \
              "data-[liquid-glass-tone=dark]:text-background dark:data-[liquid-glass-tone=dark]:text-foreground " \
              "data-[liquid-glass-tone=light]:text-foreground dark:data-[liquid-glass-tone=light]:text-background"

      base "rounded-[28px]"

      variant :material, {
        clear: CLEAR,
        tinted: ""
      }

      # Two soft layers under the card, below the glass: an outer shadow never paints inside its own box.
      element :canvas, ""
      element :shadow, "pointer-events-none absolute inset-0 -z-2 rounded-[inherit] " \
                       "shadow-[0_16.5px_36px_rgb(0_0_0/0.08),0_26.4px_55.9px_rgb(0_0_0/0.08)]"
    end
  end
end
