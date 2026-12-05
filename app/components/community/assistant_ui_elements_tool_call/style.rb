# frozen_string_literal: true

module Community
  module AssistantUiElementsToolCall
    # The original's trigger, chip, check and panel classes.
    class Style < Poetry::Core::Style
      base ""

      element :trigger, "group/trigger text-muted-foreground hover:text-foreground/90 flex w-full items-center gap-2 rounded-md py-1 " \
                        "text-[13.5px] transition-colors outline-none"
      element :chevron, "size-3.5 shrink-0 opacity-60 transition-transform duration-200 ease-[cubic-bezier(0.32,0.72,0,1)] " \
                        "group-data-panel-open/trigger:rotate-90 motion-reduce:transition-none"
      element :query, "bg-foreground/[0.06] text-foreground/70 min-w-0 truncate rounded-md px-1.5 py-0.5"
      element :end, "ms-auto flex w-4 shrink-0 items-center justify-end"
      element :check, "size-3.5 shrink-0 text-success community-assistant-ui-elements-tool-call-check"
      element :failed, "size-3.5 shrink-0 text-destructive community-assistant-ui-elements-tool-call-check"
      element :panel, "mt-2 overflow-hidden rounded-2xl text-xs"
    end
  end
end
