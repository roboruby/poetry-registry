# frozen_string_literal: true

module Community
  module AssistantUiElementsToolTimeline
    # The original's trigger, step and stat classes.
    class Style < Poetry::Core::Style
      base ""

      element :trigger, "group/trigger text-muted-foreground hover:text-foreground/90 flex items-center gap-1.5 rounded-md py-1 " \
                        "text-[13.5px] transition-colors outline-none"
      element :chevron, "size-3.5 shrink-0 opacity-60 transition-transform duration-200 ease-[cubic-bezier(0.32,0.72,0,1)] " \
                        "group-data-panel-open/trigger:rotate-90 motion-reduce:transition-none"
      element :steps, "flex flex-col gap-2.5 ps-4 pt-2.5"
      element :step, "community-assistant-ui-elements-tool-timeline-in text-muted-foreground flex items-center gap-2 text-[13.5px]"
      element :icon, "text-muted-foreground size-3.5 shrink-0"
      element :chip, "bg-foreground/[0.06] text-foreground/70 rounded-md px-1.5 py-0.5 font-mono text-[11px]"
      element :stats, "flex flex-wrap gap-1.5 pt-1"
      element :stat, "bg-foreground/[0.06] text-foreground/70 inline-flex items-center gap-1 rounded-md px-1.5 py-0.5 font-mono text-[11px]"
    end
  end
end
