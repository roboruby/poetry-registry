# frozen_string_literal: true

module Community
  module CultUiGradientButtonGroup
    # The group's layout: a centred row scaled down on narrow screens (0.72,
    # 0.82 from sm, 0.9 from md, 1 from lg), a bezel round a raised nav of
    # 76 px icon buttons, and the theme toggle beside it. The gradients,
    # insets, the spinning ring and every state are the item's stylesheet.
    class Style < Poetry::Core::Style
      base "flex w-full min-w-0 justify-center py-1"

      element :body, "relative inline-flex min-w-max origin-center scale-[0.72] items-center sm:scale-[0.82] " \
                     "md:scale-[0.9] lg:scale-100"
      element :bezel, "bg-muted dark:bg-background absolute -inset-[4px] rounded-[28px] border transition-colors duration-300"
      element :nav, "relative inline-flex items-center gap-3 rounded-[24px] p-1.5"
      element :item, "text-muted-foreground/70 hover:text-muted-foreground aria-[current=page]:text-foreground " \
                     "focus-visible:outline-ring relative flex size-[76px] items-center justify-center rounded-[18px] " \
                     "transition-colors duration-300 focus-visible:outline-2 focus-visible:outline-offset-2"
      element :indicator, "pointer-events-none absolute inset-0"
      element :well, "absolute inset-0 rounded-[18px] transition-colors duration-300"
      element :ring, "absolute inset-[3px] overflow-hidden rounded-[15px]"
      element :spin, "absolute inset-[-60%] origin-center will-change-transform"
      element :gap, "absolute inset-[6px] rounded-[12px] transition-colors duration-300"
      element :face, "relative z-10 flex items-center justify-center rounded-[10px]"
      element :edge, "absolute inset-0 rounded-[10px] border"
      element :glyph, "relative z-10"
      element :icon, "size-6 stroke-[1.5px]"
      element :tray, "relative z-[1] flex items-center px-4"
      element :toggle, "text-foreground/85 hover:text-foreground dark:text-foreground dark:hover:text-foreground/80 " \
                       "focus-visible:outline-ring relative flex size-[60px] items-center justify-center rounded-[16px] " \
                       "transition-colors focus-visible:outline-2 focus-visible:outline-offset-2"
      element :sun, "hidden dark:block"
      element :moon, "block dark:hidden"
      element :to_dark, "sr-only dark:hidden"
      element :to_light, "sr-only hidden dark:inline"
    end
  end
end
