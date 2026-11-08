# frozen_string_literal: true

module Community
  module ManifestStatCard
    # Style dictionary: a full-width grid of bordered cards, tighter on a
    # phone, with success and destructive tokens for the trend.
    class Style < Poetry::Core::Style
      base "w-full min-w-0"

      element :grid, "grid grid-cols-2 gap-2 sm:grid-cols-3 sm:gap-4"
      element :item, "space-y-0.5 rounded-md border bg-card p-2 sm:space-y-1 sm:rounded-lg sm:p-3"
      element :label, "text-[10px] text-muted-foreground sm:text-xs"
      element :value, "text-base font-bold sm:text-xl"
      element :change, "flex shrink-0 items-center gap-0.5 text-[10px] font-medium text-muted-foreground sm:text-xs " \
                       "data-[trend=up]:text-success data-[trend=down]:text-destructive"
      element :note, "text-[10px] text-muted-foreground sm:text-xs"
    end
  end
end
