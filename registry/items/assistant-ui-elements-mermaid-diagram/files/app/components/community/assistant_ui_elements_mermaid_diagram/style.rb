# frozen_string_literal: true

module Community
  module AssistantUiElementsMermaidDiagram
    # Style dictionary for the Mermaid diagram: the muted panel the SVG sits
    # on, the source fallback, the pulsing skeleton, the hover-revealed
    # maximize button and the full-screen pan-and-zoom layer.
    class Style < Poetry::Core::Style
      base "group/aui-mermaid relative w-full min-w-0"

      element :skeleton, "flex h-32 animate-pulse items-center justify-center gap-3 rounded-b-lg bg-muted p-4 motion-reduce:animate-none"
      element :skeleton_box, "h-8 w-20 rounded-md bg-muted-foreground/20"
      element :skeleton_line, "h-px w-10 bg-muted-foreground/20"
      element :fallback, "rounded-b-lg bg-muted/75"
      element :code, "overflow-x-auto p-4 text-sm"
      element :message, "border-t border-border px-4 py-1.5 text-xs text-muted-foreground"
      element :diagram, "overflow-x-auto rounded-b-lg bg-muted p-2 [&_svg]:mx-auto [&_svg]:h-auto [&_svg]:max-w-full"
      element :trigger, "absolute top-2 right-2 rounded-md border border-border bg-background p-1.5 text-muted-foreground opacity-0 transition " \
                        "group-hover/aui-mermaid:opacity-100 hover:border-muted-foreground/70 hover:text-foreground focus-visible:opacity-100"
      element :trigger_icon, "size-3.5"
      element :overlay, "fixed inset-0 z-50 m-0 h-full max-h-none w-full max-w-none overflow-hidden border-0 bg-background p-0 text-foreground backdrop:bg-transparent"
      element :viewport, "h-full w-full cursor-grab touch-none overflow-hidden active:cursor-grabbing"
      element :zoom_content, "flex h-full w-full origin-top-left items-center justify-center [&_svg]:max-h-[80vh] [&_svg]:max-w-[90vw]"
      element :toolbar, "absolute top-4 right-4 flex items-center gap-1 rounded-lg border border-border bg-background p-1"
      element :tool, "rounded-sm p-1.5 text-muted-foreground hover:text-foreground"
      element :tool_icon, "size-4"
    end
  end
end
