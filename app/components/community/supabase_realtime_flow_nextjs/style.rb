# frozen_string_literal: true

module Community
  module SupabaseRealtimeFlowNextjs
    # Style dictionary for the flow. The diagram itself is the original's
    # canvas, dressed in theme tokens by the item's stylesheet; these are its
    # shell (the server's diagram in the canvas's default look: card nodes
    # with a foreground border and dark handles, muted curves, a dotted pane
    # and the controls bar at the bottom left) and the syncing overlay.
    class Style < Poetry::Core::Style
      base "relative w-full min-w-0 overflow-hidden"

      element :island, "size-full"
      element :pane, "absolute inset-0 z-0 select-none overflow-hidden bg-background"
      element :viewport, "absolute left-0 top-0 origin-top-left"
      element :edges, "pointer-events-none absolute left-0 top-0 overflow-visible"
      element :edge_path, "fill-none stroke-muted-foreground/60 [stroke-width:1]"
      element :labels, "absolute left-0 top-0"
      element :edge_label, "pointer-events-none absolute -translate-x-1/2 -translate-y-1/2 whitespace-nowrap rounded-xs bg-background px-1 text-[10px] text-foreground"
      element :nodes, "absolute left-0 top-0"
      element :node, "absolute rounded-sm border border-foreground bg-card p-2.5 text-center text-xs text-card-foreground"
      element :handle, "absolute left-1/2 z-[1] size-1.5 -translate-x-1/2 rounded-full border border-background bg-foreground"
      element :handle_top, "top-0 -translate-y-1/2"
      element :handle_bottom, "bottom-0 translate-y-1/2"
      element :controls, "absolute bottom-[15px] left-[15px] z-[5] flex flex-col shadow-md"
      element :control, "flex size-[26px] items-center justify-center border-b bg-background p-1 text-foreground last:border-b-0 [&_svg]:size-3"
      element :overlay, "absolute inset-0 z-10 flex items-center justify-center bg-background/80 px-6 text-center backdrop-blur-[2px]"
      element :overlay_text, "text-sm text-muted-foreground data-[status=error]:font-medium data-[status=error]:text-destructive"
    end
  end
end
