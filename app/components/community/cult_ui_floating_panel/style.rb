# frozen_string_literal: true

module Community
  module CultUiFloatingPanel
    # Style dictionary for the floating panel: a trigger that grows on hover
    # and shrinks on a press, its words set semibold; a <dialog> that fills
    # the window without a box of its own, holding the blur layer and the
    # panel the controller places under the trigger (the original's 50%
    # when it has no place yet); the panel's title row; and the parts a
    # panel holds: a form, a label that hides while the note has text, the
    # bare note field, a header, a body, a footer, the close and submit
    # buttons and a full-width row.
    class Style < Poetry::Core::Style
      base "relative"

      element :trigger, "inline-flex hover:scale-105 active:scale-95"
      element :control, "border border-foreground/10"
      element :trigger_label, "inline-block font-semibold"
      element :dialog, "fixed inset-0 m-0 size-full max-h-none max-w-none overflow-visible border-0 bg-transparent " \
                       "p-0 text-inherit outline-none backdrop:bg-transparent"
      element :layer, "absolute inset-0 data-open:backdrop-blur-xs"
      element :content, "fixed top-1/2 left-1/2 max-w-[calc(100vw-1rem)] origin-top-left overflow-hidden rounded-xl " \
                        "border bg-popover text-popover-foreground shadow-lg outline-none"
      element :heading, "bg-popover px-4 py-2"
      element :title, "text-sm font-semibold"
      element :form, "flex h-full flex-col"
      element :label, "mb-2 block text-sm font-medium"
      element :textarea, "h-full w-full resize-none rounded-md bg-transparent px-4 py-3 text-sm outline-none"
      element :header, "px-4 py-2 font-semibold"
      element :body, "p-4"
      element :footer, "flex items-center justify-between px-4 py-3"
      element :close, "-m-2 hover:scale-110 active:scale-90"
      element :submit, "ml-1 text-muted-foreground hover:scale-105 hover:text-foreground active:scale-95 " \
                       "dark:text-foreground"
      element :button, "flex w-full items-center gap-2 rounded-md px-4 py-2 text-left text-sm outline-none " \
                       "transition-[background-color,color,scale] hover:bg-accent hover:text-accent-foreground " \
                       "focus-visible:bg-accent focus-visible:text-accent-foreground active:scale-[0.98]"
    end
  end
end
