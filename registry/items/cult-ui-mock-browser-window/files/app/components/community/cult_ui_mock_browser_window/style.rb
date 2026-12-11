# frozen_string_literal: true

module Community
  module CultUiMockBrowserWindow
    # Style dictionary for the window. The root names its group, and every
    # part reads the root's data attributes through it: the size's height
    # and widest width, the variant's header, lights and address bar, the
    # header style's address bar, and the sidebar's side, width and
    # visibility. The window's shadows, the address bar's inset shadow and
    # the lights' own colours are in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "group/cult-ui-mock-browser-window relative flex flex-col rounded-2xl border border-border bg-background " \
           "mask-b-from-50% data-[size=sm]:h-64 data-[size=sm]:max-w-sm data-[size=md]:h-80 data-[size=md]:max-w-2xl " \
           "data-[size=lg]:h-96 data-[size=lg]:max-w-4xl data-[size=xl]:h-[32rem] data-[size=xl]:max-w-6xl"

      element :header, "flex h-11 items-center overflow-hidden border-b border-foreground/5 bg-muted/10 px-4 " \
                       "group-data-[variant=generic]/cult-ui-mock-browser-window:overflow-visible " \
                       "group-data-[variant=generic]/cult-ui-mock-browser-window:bg-muted/20"

      element :lights, "flex gap-2 group-data-[variant=chrome]/cult-ui-mock-browser-window:gap-1.5"
      element :light, "group/cult-ui-mock-browser-window-light flex size-2 cursor-pointer items-center " \
                      "justify-center rounded-full border border-foreground/20 bg-muted transition-colors " \
                      "group-data-[variant=chrome]/cult-ui-mock-browser-window:border-0"
      element :mark, "hidden h-0.5 w-1.5 opacity-0 transition-opacity " \
                     "group-hover/cult-ui-mock-browser-window-light:opacity-100"
      element :zoom_mark, "hidden size-1 border opacity-0 transition-opacity " \
                          "group-hover/cult-ui-mock-browser-window-light:opacity-100"

      element :address, "ml-4 flex flex-1 justify-center " \
                        "group-data-[header-style=minimal]/cult-ui-mock-browser-window:hidden"
      element :address_bar, "flex max-w-md min-w-[200px] items-center gap-2 rounded-full border border-foreground/5 " \
                             "bg-muted/30 px-4 py-2 text-xs text-muted-foreground/70 backdrop-blur-sm " \
                             "transition-colors group-data-[variant=safari]/cult-ui-mock-browser-window:rounded-lg " \
                             "group-data-[variant=safari]/cult-ui-mock-browser-window:bg-muted/20"
      element :lock, "size-3 shrink-0 text-muted-foreground/60"
      element :url, "truncate"

      element :body, "flex h-0 flex-1 group-data-[sidebar-position=top]/cult-ui-mock-browser-window:flex-col " \
                     "group-data-[sidebar-position=bottom]/cult-ui-mock-browser-window:flex-col"
      element :sidebar, "shrink-0 border-foreground/5 bg-muted/20 " \
                        "group-data-[size=sm]/cult-ui-mock-browser-window:w-32 " \
                        "group-data-[size=md]/cult-ui-mock-browser-window:w-48 " \
                        "group-data-[size=lg]/cult-ui-mock-browser-window:w-56 " \
                        "group-data-[size=xl]/cult-ui-mock-browser-window:w-64 " \
                        "group-data-[sidebar-position=left]/cult-ui-mock-browser-window:border-r " \
                        "group-data-[sidebar-position=right]/cult-ui-mock-browser-window:order-last " \
                        "group-data-[sidebar-position=right]/cult-ui-mock-browser-window:border-l " \
                        "group-data-[sidebar-position=top]/cult-ui-mock-browser-window:h-16 " \
                        "group-data-[sidebar-position=top]/cult-ui-mock-browser-window:max-w-full " \
                        "group-data-[sidebar-position=top]/cult-ui-mock-browser-window:min-w-full " \
                        "group-data-[sidebar-position=top]/cult-ui-mock-browser-window:overflow-hidden " \
                        "group-data-[sidebar-position=top]/cult-ui-mock-browser-window:border-b " \
                        "group-data-[sidebar-position=bottom]/cult-ui-mock-browser-window:order-last " \
                        "group-data-[sidebar-position=bottom]/cult-ui-mock-browser-window:h-16 " \
                        "group-data-[sidebar-position=bottom]/cult-ui-mock-browser-window:max-w-full " \
                        "group-data-[sidebar-position=bottom]/cult-ui-mock-browser-window:min-w-full " \
                        "group-data-[sidebar-position=bottom]/cult-ui-mock-browser-window:overflow-hidden " \
                        "group-data-[sidebar-position=bottom]/cult-ui-mock-browser-window:border-t " \
                        "group-data-[show-sidebar=false]/cult-ui-mock-browser-window:hidden"
      element :sidebar_list, "flex flex-col gap-1 p-3 " \
                             "group-data-[sidebar-position=top]/cult-ui-mock-browser-window:flex-row " \
                             "group-data-[sidebar-position=bottom]/cult-ui-mock-browser-window:flex-row"
      element :sidebar_item, "flex cursor-pointer items-center gap-2 rounded px-2 py-1.5 text-sm transition-colors"
      element :active_item, "border border-primary/5 bg-primary/5 text-primary"
      element :idle_item, "text-muted-foreground hover:bg-muted/20 hover:text-foreground"
      element :sidebar_icon, "size-4 shrink-0"
      element :sidebar_label, "flex-1 truncate"
      element :sidebar_badge, "min-w-4 rounded-full bg-primary/5 px-1.5 py-0.5 text-center text-xs text-primary"

      element :content, "relative min-h-0 min-w-0 flex-1"
    end
  end
end
