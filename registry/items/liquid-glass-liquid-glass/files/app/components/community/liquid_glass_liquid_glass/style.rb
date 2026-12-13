# frozen_string_literal: true

module Community
  module LiquidGlassLiquidGlass
    # Style dictionary for the glass surface: a pill unless class: gives it
    # other corners (the glass takes the host's corners). Clear glass wears
    # its look before the glass draws, which stays without WebGL2: a
    # translucent fill of the page's colour, a hairline, a small shadow and
    # a backdrop blur. Its text follows the tone the glass ends up: light
    # text on dark glass, dark text on light glass, in either scheme. The
    # item's stylesheet drops the fill, the hairline, the shadow and the
    # blur once the glass draws, places the host and lays out the canvas.
    class Style < Poetry::Core::Style
      # The look before the glass draws, and the text on the glass once it does.
      CLEAR = "border border-foreground/10 bg-background/60 text-foreground shadow-sm backdrop-blur-md " \
              "dark:border-foreground/15 dark:bg-foreground/10 " \
              "data-[liquid-glass-tone=dark]:text-background dark:data-[liquid-glass-tone=dark]:text-foreground " \
              "data-[liquid-glass-tone=light]:text-foreground dark:data-[liquid-glass-tone=light]:text-background"

      base "rounded-full"

      variant :material, {
        clear: CLEAR,
        tinted: ""
      }

      element :canvas, ""
    end
  end
end
