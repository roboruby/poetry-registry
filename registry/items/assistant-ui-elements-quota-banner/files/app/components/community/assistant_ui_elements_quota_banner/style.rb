# frozen_string_literal: true

module Community
  module AssistantUiElementsQuotaBanner
    # The original's banner, meter and button classes.
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} flex w-full max-w-sm flex-col gap-2.5 rounded-2xl p-3.5"

      element :top, "flex items-baseline gap-2"
      element :left, "text-[13.5px] font-medium"
      element :resets, "text-muted-foreground ms-auto tabular-nums"
      element :meter, "bg-foreground/[0.06] inset-ring-border h-1 w-full overflow-hidden rounded-full inset-ring forced-colors:border"
      element :fill, "block h-full rounded-full transition-[width] duration-500 forced-color-adjust-none motion-reduce:transition-none"
      element :bottom, "flex items-center gap-2"
      element :used, "text-muted-foreground tabular-nums"
      element :upgrade, "ms-auto flex h-7 items-center rounded-full px-3 text-xs font-medium"
      element :form, "ms-auto flex"
    end
  end
end
