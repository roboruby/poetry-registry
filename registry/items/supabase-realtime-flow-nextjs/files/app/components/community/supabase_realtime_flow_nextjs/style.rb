# frozen_string_literal: true

module Community
  module SupabaseRealtimeFlowNextjs
    # Style dictionary for the flow: the original canvas's default look in theme
    # tokens. Card nodes with a foreground border and dark handles, muted
    # curves, a dotted pane, a stacked controls bar at the bottom left and
    # a blurred overlay for the syncing and error states.
    class Style < Poetry::Core::Style
      base "group/flow relative w-full min-w-0 overflow-hidden"

      element :pane, "absolute inset-0 z-0 cursor-grab touch-none select-none overflow-hidden data-[dragging]:cursor-grabbing"
      element :viewport, "absolute left-0 top-0 origin-top-left group-data-[status=error]/flow:invisible group-data-[status=syncing]/flow:invisible"
      element :edges, "pointer-events-none absolute left-0 top-0 overflow-visible"
      element :edge, "outline-none"
      element :edge_path, "fill-none stroke-muted-foreground/60 [stroke-width:1]"
      element :edge_hit, "fill-none stroke-transparent [stroke-width:20]"
      element :connection, "fill-none stroke-muted-foreground [stroke-width:1]"
      element :labels, "absolute left-0 top-0"
      element :edge_label, "pointer-events-none absolute -translate-x-1/2 -translate-y-1/2 whitespace-nowrap rounded-xs bg-background px-1 text-xs text-foreground"
      element :nodes, "absolute left-0 top-0"
      element :node, "absolute cursor-grab touch-none rounded-sm border border-foreground bg-card p-2.5 text-center text-xs " \
                     "text-card-foreground outline-none focus-visible:ring-2 focus-visible:ring-ring " \
                     "data-[dragging]:cursor-grabbing group-data-[locked]/flow:cursor-default"
      element :handle, "absolute left-1/2 z-[1] size-1.5 -translate-x-1/2 cursor-crosshair rounded-full border border-background bg-foreground " \
                       "before:absolute before:-inset-2 before:content-[''] group-data-[locked]/flow:cursor-default"
      element :handle_top, "top-0 -translate-y-1/2"
      element :handle_bottom, "bottom-0 translate-y-1/2"
      element :controls, "absolute bottom-[15px] left-[15px] z-[5] flex flex-col shadow-md"
      element :control, "flex size-[26px] items-center justify-center border-b bg-background p-1 text-foreground last:border-b-0 " \
                        "hover:bg-muted focus-visible:outline-2 focus-visible:outline-ring [&_svg]:size-3"
      element :unlocked_icon, "contents group-data-[locked]/flow:hidden"
      element :locked_icon, "hidden group-data-[locked]/flow:contents"
      element :overlay, "absolute inset-0 z-10 flex items-center justify-center bg-background/80 px-6 text-center backdrop-blur-[2px] [&[hidden]]:hidden"
      element :overlay_text, "text-sm text-muted-foreground data-[status=error]:font-medium data-[status=error]:text-destructive"
    end
  end
end
