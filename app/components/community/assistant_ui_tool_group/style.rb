# frozen_string_literal: true

module Community
  module AssistantUiToolGroup
    # Style dictionary for the tool group: the three variants (outline,
    # ghost, muted) for the root, trigger, label and the panel's inner
    # column, and the height-animated panel.
    class Style < Poetry::Core::Style
      base "group/tool-group-root w-full"

      element :outline, "rounded-lg border py-3"
      element :ghost, ""
      element :muted, "rounded-lg border border-muted-foreground/30 bg-muted/30 py-3"
      element :collapsible, "group/tool-group-collapsible w-full"

      element :trigger_outline, "group/trigger flex w-full origin-left items-center gap-2 px-4 text-sm transition-[color,scale] active:scale-[0.98]"
      element :trigger_ghost, "group/trigger flex origin-left items-center gap-2 py-1.5 text-sm text-muted-foreground transition-[color,scale] hover:text-foreground active:scale-[0.98]"
      element :trigger_muted, "group/trigger flex w-full origin-left items-center gap-2 px-4 text-sm transition-[color,scale] active:scale-[0.98]"

      element :label_outline, "inline-block grow text-start text-xs leading-none font-medium"
      element :label_ghost, "inline-block text-start text-xs leading-none font-normal"
      element :label_muted, "inline-block grow text-start text-xs leading-none font-medium"
      element :shimmer, "community-assistant-ui-tool-group-shimmer"

      element :loader, "size-3 shrink-0 animate-spin [animation-duration:0.6s] motion-reduce:animate-none"
      element :chevron, "size-3 shrink-0 -rotate-90 transition-transform duration-200 ease-[cubic-bezier(0.32,0.72,0,1)] " \
                        "group-data-open/tool-group-collapsible:rotate-0 motion-reduce:transition-none"

      element :panel, "relative h-(--collapsible-panel-height) overflow-hidden text-sm outline-none transition-[height] duration-200 " \
                      "ease-[cubic-bezier(0.32,0.72,0,1)] data-starting-style:h-0 data-ending-style:h-0 data-closed:pointer-events-none " \
                      "motion-reduce:transition-none"
      element :inner_outline, "community-assistant-ui-tool-group-inner mt-3 flex flex-col gap-2 border-t px-4 pt-3"
      element :inner_ghost, "community-assistant-ui-tool-group-inner mt-1 flex flex-col gap-1"
      element :inner_muted, "community-assistant-ui-tool-group-inner mt-3 flex flex-col gap-2 border-t px-4 pt-3"
    end
  end
end
