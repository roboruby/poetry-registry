# frozen_string_literal: true

module Community
  module KiboUiDialogStack
    # The dialog fills the window with no chrome of its own and centres the
    # column of panels; its backdrop is the dimmed window. A panel in front
    # is in the flow; the others sit over it from the top, which the item's
    # css steps up and narrows by their distance from the active one.
    class Style < Poetry::Core::Style
      base "inline-flex"

      element :dialog, "m-0 h-dvh max-h-none w-dvw max-w-none items-center justify-center overflow-visible " \
                       "border-0 bg-transparent p-0 text-foreground open:flex backdrop:bg-black/80"
      element :body, "relative flex w-full max-w-lg flex-col items-center justify-center"
      element :panel, "h-auto rounded-lg border bg-background p-6 text-foreground shadow-lg " \
                      "transition-all duration-300"
      element :panel_body, "h-full w-full transition-all duration-300"
      element :header, "flex flex-col space-y-1.5 text-center outline-none sm:text-left"
      element :title, "text-lg leading-none font-semibold tracking-tight outline-none"
      element :description, "text-sm text-muted-foreground"
      element :footer, "flex items-center justify-between space-x-2 pt-4"
      element :next_button, "ml-auto"
      element :previous_button, ""
    end
  end
end
