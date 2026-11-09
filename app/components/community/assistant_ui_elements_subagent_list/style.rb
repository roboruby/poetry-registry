# frozen_string_literal: true

module Community
  module AssistantUiElementsSubagentList
    # The original's list, card, bar and fill classes.
    class Style < Poetry::Core::Style
      base "flex w-full max-w-xs flex-col gap-2"

      element :card, "flex flex-col gap-2 rounded-2xl px-3.5 py-2.5"
      element :summary_card, "community-assistant-ui-elements-subagent-list-summary flex flex-col gap-2 rounded-2xl px-3.5 py-2.5"
      element :line, "flex items-center gap-2"
      element :check, "community-assistant-ui-elements-subagent-list-check size-3.5 shrink-0 text-success"
      element :spinner, "text-muted-foreground size-3.5 shrink-0 animate-spin motion-reduce:animate-none"
      element :name, "flex-1 truncate text-[13.5px]"
      element :model, "text-muted-foreground"
      element :track, "bg-foreground/[0.06] inset-ring-border h-[3px] w-full overflow-hidden rounded-full inset-ring forced-colors:outline"
      element :fill, "block h-full rounded-full transition-[width] duration-700 forced-color-adjust-none"
      element :fill_done, "bg-success/70"
      element :fill_running, "bg-foreground/60"
      element :sweep, "community-assistant-ui-elements-subagent-list-sweep block h-full w-full rounded-full"
    end
  end
end
