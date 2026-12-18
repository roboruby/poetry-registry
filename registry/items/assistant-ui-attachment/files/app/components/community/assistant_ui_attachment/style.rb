# frozen_string_literal: true

module Community
  module AssistantUiAttachment
    # Style dictionary: the row (end-aligned under a message, a sideways
    # scroller in the composer), the 56px tile with its inset ring and
    # hover wash (radius in the item's stylesheet), the veils, the scrim
    # remove button in the corner, the preview dialog and the add button.
    class Style < Poetry::Core::Style
      base "flex w-full flex-row gap-2 empty:hidden " \
           "data-[source=message]:col-span-full data-[source=message]:col-start-1 data-[source=message]:row-start-1 " \
           "data-[source=message]:justify-end data-[source=composer]:items-center data-[source=composer]:overflow-x-auto"

      element :item, "relative shrink-0"
      element :item_composer, "relative shrink-0 animate-in fade-in-0 zoom-in-95 duration-200 motion-reduce:animate-none"
      element :wrapper, "contents"
      element :tile, "community-assistant-ui-attachment-tile relative block size-14 overflow-hidden bg-muted p-0 outline-none transition-transform " \
                     "after:pointer-events-none after:absolute after:inset-0 after:rounded-[inherit] after:ring-1 " \
                     "after:ring-foreground/10 after:transition-colors after:ring-inset hover:after:bg-foreground/10 " \
                     "focus-visible:ring-1 focus-visible:ring-ring/50 motion-reduce:transition-none " \
                     "cursor-default data-[preview]:cursor-zoom-in data-[preview]:active:scale-[0.96] " \
                     "data-[error]:after:ring-destructive/60"
      element :thumb, "size-full! rounded-none! after:hidden *:rounded-none!"
      element :fallback_icon, "size-6 stroke-[1.5px] text-muted-foreground/80"
      element :uploading, "absolute inset-0 flex items-center justify-center bg-background/60 backdrop-blur-[2px] " \
                          "animate-in fade-in-0 motion-reduce:animate-none"
      element :failed, "absolute inset-0 flex items-center justify-center bg-background/70 backdrop-blur-[2px] " \
                       "animate-in fade-in-0 motion-reduce:animate-none"
      element :spinner, "size-4 animate-spin text-muted-foreground motion-reduce:animate-none"
      element :alert, "size-4 text-destructive"
      element :error_message, ""
      element :remove_control, "contents"
      element :remove, "absolute end-1 top-1 size-5! rounded-full p-0! bg-foreground/60! text-background! " \
                       "after:absolute after:-inset-1.5 hover:bg-foreground/80! hover:text-background! " \
                       "active:scale-[0.96] motion-reduce:transition-none"
      element :remove_icon, "size-3! stroke-[2.5px]"
      element :preview_dialog, "community-assistant-ui-attachment-dialog p-2 sm:max-w-3xl"
      element :preview_frame, "relative mx-auto flex max-h-[80dvh] w-full items-center justify-center overflow-hidden " \
                              "rounded-sm bg-background"
      element :preview_image, "block h-auto max-h-[80vh] w-auto max-w-full rounded-sm object-contain"
      element :add, "size-7! rounded-full text-muted-foreground hover:bg-muted-foreground/15 hover:text-foreground " \
                    "active:scale-[0.96] motion-reduce:transition-none dark:border-muted-foreground/15 " \
                    "dark:hover:bg-muted-foreground/30"
      element :add_icon, "size-4"
    end
  end
end
