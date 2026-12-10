# frozen_string_literal: true

module Community
  module CultUiPopover
    # Style dictionary for the popover: the root isolated as the original's
    # is, the panel's size, corners and flat border (laid over the morphing
    # popover's panel), and the parts the panel holds: a form that fills
    # it, the travelling placeholder over the note, the bare note field, a
    # footer, a header, a body and a menu row.
    class Style < Poetry::Core::Style
      base "isolate"

      element :panel, "h-[200px] w-[min(364px,calc(100vw-2rem))] rounded-xl p-0 shadow-none"
      element :form, "flex h-full flex-col"
      element :label, "pointer-events-none absolute top-3 left-4 text-sm text-muted-foreground select-none"
      element :textarea, "h-full w-full resize-none rounded-md bg-transparent px-4 py-3 text-sm outline-none"
      element :footer, "flex items-center justify-between px-4 py-3"
      element :close, "-ml-2"
      element :submit, "text-muted-foreground hover:text-foreground"
      element :header, "px-4 py-2 font-semibold"
      element :body, "p-4"
      element :button, "flex w-full items-center gap-2 rounded-md px-4 py-2 text-left text-sm outline-none " \
                       "hover:bg-accent hover:text-accent-foreground focus-visible:bg-accent " \
                       "focus-visible:text-accent-foreground"
    end
  end
end
