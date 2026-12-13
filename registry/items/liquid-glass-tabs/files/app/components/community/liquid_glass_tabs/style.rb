# frozen_string_literal: true

module Community
  module LiquidGlassTabs
    # Style dictionary for the glass tabs, as the original lays them out: a
    # translucent track with the options side by side in a pill, or stacked
    # with outer corners concentric with the options (an option's half
    # height plus the padding). An option is a pill of semibold text on one
    # line, quieter until it is selected or hovered. The selected option
    # holds the resting pill: the page's background in light, a step above
    # the track in dark (--liquid-glass-tabs-raised, the item's css). While
    # the lens shows the pill hides and the labels stop easing their colour;
    # while it is clear glass the selected label reads as unselected, so the
    # lens shows it in the selected colour where it covers it.
    class Style < Poetry::Core::Style
      base "relative isolate inline-flex gap-1 bg-foreground/5 p-1 dark:bg-foreground/8"

      variant :orientation, {
        horizontal: "items-center rounded-full",
        vertical: "flex-col items-stretch"
      }

      variant :size, { sm: "", md: "", lg: "" }

      compound({ orientation: :vertical, size: :sm }, "rounded-[18px]")
      compound({ orientation: :vertical, size: :md }, "rounded-[20px]")
      compound({ orientation: :vertical, size: :lg }, "rounded-[24px]")

      # The lens's canvas: the item's css places it until the lens sizes it.
      element :lens, ""

      element :option, "relative inline-flex cursor-pointer items-center justify-center rounded-full font-semibold " \
                       "whitespace-nowrap outline-none transition-colors duration-200 select-none " \
                       "text-muted-foreground not-aria-checked:hover:text-foreground aria-checked:text-foreground " \
                       "aria-checked:in-data-[liquid-glass-traveling]:text-muted-foreground " \
                       "in-data-[liquid-glass-moving]:transition-none " \
                       "focus-visible:ring-2 focus-visible:ring-ring [&_svg]:shrink-0"
      element :option_sm, "h-7 gap-1.5 px-3 text-xs [&_svg]:size-3.5"
      element :option_md, "h-8 gap-1.5 px-3.5 text-[13px] [&_svg]:size-4"
      element :option_lg, "h-10 gap-2 px-4 text-sm [&_svg]:size-4"

      element :highlight, "absolute inset-0 rounded-full in-data-[liquid-glass-moving]:opacity-0"
      element :highlight_color, "bg-background dark:bg-(--liquid-glass-tabs-raised)"

      element :icon, "relative z-20 flex"
      element :label, "relative z-20"
      element :input, "sr-only"
    end
  end
end
