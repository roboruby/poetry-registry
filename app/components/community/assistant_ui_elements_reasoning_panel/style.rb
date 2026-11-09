# frozen_string_literal: true

module Community
  module AssistantUiElementsReasoningPanel
    # The original's trigger, timeline list and step classes.
    class Style < Poetry::Core::Style
      base ""

      element :trigger, "group/trigger text-muted-foreground hover:text-foreground/90 flex items-center gap-1.5 py-1 text-[13.5px] " \
                        "transition-[color,scale] outline-none active:scale-[0.98]"
      element :chevron, "size-3.5 shrink-0 opacity-60 transition-transform duration-200 ease-[cubic-bezier(0.32,0.72,0,1)] " \
                        "group-data-panel-open/trigger:rotate-180 motion-reduce:transition-none"
      element :steps, "flex flex-col gap-4 pt-3 pb-1"
      element :step, "community-assistant-ui-elements-reasoning-panel-step flex gap-3"
      element :dot, "mt-[7px] size-[5px] shrink-0 rounded-full transition-colors duration-300"
      element :text, "flex min-w-0 flex-1 flex-col"
      element :title, "text-foreground/90 text-[13.5px] font-medium"
      element :body, "text-muted-foreground mt-0.5 text-[13px] leading-relaxed break-words"
      element :elapsed, "#{Community::AssistantUiElementsSurfacesHelper::MONO} text-muted-foreground tabular-nums"
    end
  end
end
