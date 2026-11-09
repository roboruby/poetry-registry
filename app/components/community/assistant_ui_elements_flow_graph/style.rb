# frozen_string_literal: true

module Community
  module AssistantUiElementsFlowGraph
    # The original's classes. The card surface (PAPER) is added by the
    # component from the shared surfaces; the active node wears the theme's
    # chart-2, the shared live colour.
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} w-full min-w-0 max-w-md overflow-x-auto rounded-2xl p-4"

      element :canvas, "relative"
      element :svg, "absolute inset-0 overflow-visible"
      element :edge, "transition-opacity duration-500 motion-reduce:transition-none"
      element :node, "community-assistant-ui-elements-flow-graph-node absolute flex items-center justify-center rounded-xl border text-center text-[11.5px] leading-tight"
      element :node_done, "border-foreground/10 bg-foreground/[0.04] text-muted-foreground"
      element :node_active, "text-foreground/90 border-chart-2/30 bg-chart-2/10"
      element :node_pending, "border-border border-dashed text-muted-foreground"
      element :label, "#{Community::AssistantUiElementsSurfacesHelper::MONO} px-2"
    end
  end
end
