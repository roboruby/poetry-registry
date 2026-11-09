# frozen_string_literal: true

module Community
  module AssistantUiElementsSpecSheet
    # The original's card, head and row classes.
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} flex w-full max-w-sm flex-col gap-3 rounded-2xl p-4"

      element :head, "flex flex-col gap-0.5"
      element :title, "text-[13.5px] font-medium"
      element :subtitle, "text-muted-foreground text-xs"
      element :rows, "flex flex-col"
      element :row, "community-assistant-ui-elements-spec-sheet-row border-foreground/[0.06] group flex items-baseline gap-3 border-t py-1.5 first:border-t-0 first:pt-0"
      element :label, "text-muted-foreground w-24 shrink-0"
      element :value, "min-w-0 flex-1 text-end text-[13px] tabular-nums text-foreground/70 group-data-[emphasis=true]:text-foreground/95 group-data-[emphasis=true]:font-medium"
    end
  end
end
