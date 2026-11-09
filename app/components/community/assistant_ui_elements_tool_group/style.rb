# frozen_string_literal: true

module Community
  module AssistantUiElementsToolGroup
    # The original's classes. The chevron turns from the root's data-open, so
    # the controller flips one attribute.
    class Style < Poetry::Core::Style
      SURFACES = Community::AssistantUiElementsSurfacesHelper

      base "group/tool-group #{SURFACES::PAPER} flex w-full max-w-sm flex-col overflow-hidden rounded-2xl"

      element :header, "flex items-center gap-2.5 px-3.5 py-2.5 text-start"
      element :header_toggle, "hover:bg-foreground/[0.03] transition-colors"
      element :chevron, "text-muted-foreground size-3 shrink-0 transition-transform duration-200 motion-reduce:transition-none " \
                        "group-data-[open=true]/tool-group:rotate-90"
      element :label, "min-w-0 flex-1 truncate text-[13.5px]"
      element :summary, "#{SURFACES::MONO} text-muted-foreground shrink-0 tabular-nums"
      element :spinner, "text-muted-foreground size-3.5 shrink-0 animate-spin motion-reduce:animate-none"
      element :failed_icon, "size-3.5 shrink-0 text-destructive"
      element :done_icon, "size-3.5 shrink-0 text-success"
      element :list, "border-foreground/[0.06] community-assistant-ui-elements-tool-group-in flex flex-col border-t"
      element :tool, "flex items-center gap-2.5 px-3.5 py-2"
      element :status, "flex size-3.5 shrink-0 items-center justify-center"
      element :tool_spinner, "text-muted-foreground size-3 animate-spin motion-reduce:animate-none"
      element :tool_failed, "size-3 text-destructive"
      element :tool_done, "size-3 text-success"
      element :name, "#{SURFACES::MONO} text-muted-foreground shrink-0"
      element :target, "text-foreground/80 min-w-0 flex-1 truncate text-[13px]"
      element :duration, "#{SURFACES::MONO} text-muted-foreground shrink-0 tabular-nums"
    end
  end
end
