# frozen_string_literal: true

module Community
  module AssistantUiElementsCostMeter
    # The original's paper card, header, share bar and model rows.
    class Style < Poetry::Core::Style
      SURFACES = Community::AssistantUiElementsSurfacesHelper

      base "#{SURFACES::PAPER} flex w-full min-w-0 max-w-sm flex-col gap-3 rounded-2xl p-4"

      element :header, "flex items-baseline gap-2"
      element :run, "text-2xl font-medium tracking-tight tabular-nums"
      element :label, "#{SURFACES::MONO} text-muted-foreground"
      element :session, "#{SURFACES::MONO} text-muted-foreground ms-auto tabular-nums"
      element :bar, "bg-foreground/[0.06] inset-ring-border flex h-1.5 w-full overflow-hidden rounded-full inset-ring forced-colors:border"
      element :segment, "h-full transition-[width] duration-500 forced-color-adjust-none motion-reduce:transition-none"
      element :segment_first, "bg-chart-2"
      element :segment_second, "bg-chart-2/55"
      element :segment_rest, "bg-foreground/25"
      element :lines, "flex flex-col gap-1.5"
      element :line, "flex flex-wrap items-baseline gap-x-2 gap-y-0.5"
      element :model, "text-foreground/75 min-w-0 grow truncate text-[13px]"
      element :figures, "ms-auto flex min-w-0 items-baseline gap-2"
      element :tokens, "#{SURFACES::MONO} text-muted-foreground truncate tabular-nums"
      element :cost, "#{SURFACES::MONO} text-foreground/75 shrink-0 tabular-nums"
    end
  end
end
