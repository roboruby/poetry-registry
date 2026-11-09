# frozen_string_literal: true

module Community
  module AssistantUiElementsConnectionState
    # The original's pill, icon, label and button classes.
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} community-assistant-ui-elements-connection-state-enter " \
           "flex w-full max-w-sm items-center gap-2.5 rounded-2xl px-3.5 py-2.5"

      element :icon, "size-3.5 shrink-0"
      element :warn, "text-warning"
      element :spin, "animate-spin text-muted-foreground motion-reduce:animate-none"
      element :ok, "text-success"
      element :label, "min-w-0 flex-1 text-[13px]"
      element :meta, "shrink-0 tabular-nums text-muted-foreground"
      element :form, "shrink-0"
      element :retry, "shrink-0 rounded-full px-2.5 py-1 text-xs font-medium text-foreground/70 transition-[background-color,color,scale] " \
                      "duration-150 hover:bg-foreground/[0.06] hover:text-foreground/95 active:scale-[0.96] disabled:pointer-events-none disabled:opacity-50"
    end
  end
end
