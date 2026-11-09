# frozen_string_literal: true

module Community
  module AssistantUiAgentStatus
    # The original's trigger, tray and row classes, on the shared mono text.
    class Style < Poetry::Core::Style
      SURFACES = Community::AssistantUiElementsSurfacesHelper

      base "w-fit max-w-full"

      element :trigger, "group/trigger max-w-full appearance-none rounded-full border-0 bg-transparent p-0 text-start " \
                        "focus-visible:ring-[3px] focus-visible:ring-ring/50 focus-visible:outline-none"
      element :chevron, "size-3 transition-transform duration-200 motion-reduce:transition-none " \
                        "group-aria-expanded/trigger:rotate-180"
      element :panel, "w-80 max-w-[calc(100vw-2rem)] bg-popover p-1"
      element :tray, "flex max-h-80 flex-col overflow-y-auto"
      element :tray_item, "flex items-center gap-2.5 rounded-lg py-2 pe-2.5 text-[13px]"
      element :label, "min-w-0 flex-1 truncate"
      element :meta, "#{SURFACES::MONO} max-w-24 shrink-0 truncate text-muted-foreground"
      element :elapsed, "#{SURFACES::MONO} shrink-0 tabular-nums text-muted-foreground"
      element :tray_more, "px-2.5 py-2 text-xs text-muted-foreground transition-colors hover:text-foreground"
    end
  end
end
