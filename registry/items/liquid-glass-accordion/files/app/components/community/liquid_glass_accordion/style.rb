# frozen_string_literal: true

module Community
  module LiquidGlassAccordion
    # Style dictionary for the glass accordion. Each pill and each tile
    # wears the frosted look before the glass draws (and for good without
    # WebGL2): a fill of the page's colour at the accordion's tint, a
    # hairline, a backdrop blur, and text that follows the tone the glass
    # ends up. A pill is as large as what it shows, its corners 28 px; tiles
    # lie against each other, overlapping by a pixel, with only the outer
    # corners round, and an open tile stands 10 px apart with all four
    # round. What Poetry's accordion parts need (the label, the card, the
    # answer and their motion) is in the item's stylesheet, keyed on these
    # slots.
    class Style < Poetry::Core::Style
      # The look before the glass draws; text follows the glass's tone once it does.
      TONE = "text-foreground data-[liquid-glass-tone=dark]:text-background " \
             "dark:data-[liquid-glass-tone=dark]:text-foreground data-[liquid-glass-tone=light]:text-foreground " \
             "dark:data-[liquid-glass-tone=light]:text-background"
      FROST = "bg-background/(--liquid-glass-accordion-tint) backdrop-blur-(--liquid-glass-accordion-blur) " \
              "backdrop-saturate-150 #{TONE}".freeze

      base "w-full"

      variant :variant, {
        pills: "@container relative isolate",
        tiles: "flex flex-col"
      }

      # The column of pills, each as wide as its label; the tiles, one block.
      element :pill_list, "flex w-full flex-col items-start gap-3"
      element :tile_list, "flex w-full flex-col"
      element :pill, "w-fit rounded-[28px] border-0 ring-1 ring-foreground/8 #{FROST}"
      element :tile, "rounded-none border border-foreground/8 px-6 first:rounded-t-[18px] last:rounded-b-[18px] " \
                     "data-[open]:my-[10px] data-[open]:rounded-[18px] [[data-open]+&]:rounded-t-[18px] " \
                     "has-[+[data-open]]:rounded-b-[18px] [[data-closed]+&]:data-[closed]:-mt-px #{FROST}"
      # A pill's plus, before its label.
      element :plus, "pointer-events-none size-7 shrink-0 [stroke-width:1.5]"
      # The span round a step or close button: it grows and fades in while a card is open.
      element :control, "inline-flex shrink-0 scale-90 opacity-0 transition-[opacity,scale] duration-150 ease-out " \
                        "data-[shown]:scale-100 data-[shown]:opacity-100 data-[shown]:duration-[250ms,150ms] " \
                        "motion-reduce:scale-100"
      # The glass button inside it: a 36 px disc, its hit area 4 px wider all round.
      element :button, "size-9! px-0! after:absolute after:-inset-1 [&_svg]:size-5! [&_svg]:[stroke-width:2.5]"
    end
  end
end
