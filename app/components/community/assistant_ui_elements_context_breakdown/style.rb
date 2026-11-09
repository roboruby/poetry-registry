# frozen_string_literal: true

module Community
  module AssistantUiElementsContextBreakdown
    # Style dictionary: the paper card, the stacked bar and the legend rows.
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} flex w-full max-w-sm flex-col gap-3 rounded-2xl p-4"

      # Default tints by position, written whole so Tailwind builds them.
      TINTS = %w[bg-chart-1 bg-chart-2 bg-chart-3 bg-chart-4 bg-chart-5].freeze

      element :header, "flex items-baseline justify-between"
      element :title, "text-[13.5px] font-medium"
      element :total, "#{Community::AssistantUiElementsSurfacesHelper::MONO} tabular-nums text-muted-foreground data-[pressure=high]:text-warning"
      element :bar, "bg-foreground/[0.06] inset-ring-border flex h-2 w-full overflow-hidden rounded-full inset-ring forced-colors:border"
      element :segment, "h-full transition-[width] duration-500 ease-out forced-color-adjust-none motion-reduce:transition-none"
      element :rows, "flex flex-col gap-1.5"
      element :row, "flex items-center gap-2"
      element :dot, "size-2 shrink-0 rounded-full forced-color-adjust-none"
      element :headroom_dot, "bg-foreground/[0.08] inset-ring-border size-2 shrink-0 rounded-full inset-ring forced-colors:border"
      element :label, "min-w-0 flex-1 truncate text-[13px] text-foreground/70"
      element :muted_label, "min-w-0 flex-1 truncate text-[13px] text-muted-foreground"
      element :count, "#{Community::AssistantUiElementsSurfacesHelper::MONO} shrink-0 tabular-nums text-muted-foreground"
    end
  end
end
