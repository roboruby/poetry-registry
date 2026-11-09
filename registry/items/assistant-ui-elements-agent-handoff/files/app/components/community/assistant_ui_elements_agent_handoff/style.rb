# frozen_string_literal: true

module Community
  module AssistantUiElementsAgentHandoff
    # The original's classes; the colour pair for live and settled is chosen
    # in the component from the same strings.
    class Style < Poetry::Core::Style
      base "flex w-full min-w-0 max-w-sm flex-col gap-2"

      element :from, "flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs text-muted-foreground transition-opacity duration-500"
      element :arrow, "size-3.5 shrink-0 transition-colors duration-500"
      element :to, "flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs transition-colors duration-500"
      element :reason, "text-xs leading-relaxed text-muted-foreground"
      element :carried, "flex flex-col gap-1"
      element :carried_item, "border-s border-foreground/12 ps-2.5 text-xs leading-relaxed text-foreground/60"
    end
  end
end
