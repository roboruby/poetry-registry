# frozen_string_literal: true

module Community
  module AssistantUiElementsAgentStatus
    # The original's pill, dot, label and trailing spot classes.
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} flex w-fit items-center gap-2.5 rounded-full py-1.5 ps-3.5 pe-1.5 max-w-full"

      element :check, "size-3 shrink-0 text-success"
      element :cross, "size-3 shrink-0 text-destructive"
      element :dot, "size-1.5 shrink-0 rounded-full motion-reduce:animate-none"
      element :dot_working, "animate-pulse bg-chart-2"
      element :dot_waiting, "border border-foreground/35"
      element :label, "community-assistant-ui-elements-agent-status-label max-w-44 truncate text-xs"
      element :elapsed, "text-muted-foreground tabular-nums"
      element :trailing, "flex size-6 shrink-0 items-center justify-center rounded-full text-muted-foreground"
      element :trailing_icon, "size-3"
    end
  end
end
