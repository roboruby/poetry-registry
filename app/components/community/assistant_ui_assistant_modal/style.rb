# frozen_string_literal: true

module Community
  module AssistantUiAssistantModal
    # Style dictionary: the 44px corner box, the round outlined button
    # whose bot and chevron icons trade places (scale, fade and blur) on
    # the trigger's data-popup-open, and the window: a 400 by 500 popover
    # panel with a hairline ring, a soft long shadow, a 12px radius, the
    # original's open and close animation and timing, a 44px header and a
    # body the thread list covers while it shows.
    class Style < Poetry::Core::Style
      base "contents"

      element :anchor, "fixed end-4 bottom-4 size-11"
      element :hint, "contents"
      element :trigger, "block size-full"
      element :button, "size-full rounded-full border border-border/60 bg-background p-0 text-foreground " \
                       "transition-[border-color,scale] duration-150 ease-out hover:border-border hover:bg-background " \
                       "motion-safe:active:scale-96 motion-reduce:transition-none group/aui-modal-trigger"
      element :closed_icon, "absolute size-5 scale-100 opacity-100 blur-[0px] transition-[scale,opacity,filter] duration-200 " \
                            "ease-[cubic-bezier(0.2,0,0,1)] group-data-popup-open/aui-modal-trigger:scale-25 " \
                            "group-data-popup-open/aui-modal-trigger:opacity-0 group-data-popup-open/aui-modal-trigger:blur-[4px] " \
                            "motion-reduce:transition-none"
      element :open_icon, "absolute size-5 scale-25 opacity-0 blur-[4px] transition-[scale,opacity,filter] duration-200 " \
                          "ease-[cubic-bezier(0.2,0,0,1)] group-data-popup-open/aui-modal-trigger:scale-100 " \
                          "group-data-popup-open/aui-modal-trigger:opacity-100 group-data-popup-open/aui-modal-trigger:blur-[0px] " \
                          "motion-reduce:transition-none"
      element :panel, "community-assistant-ui-assistant-modal-panel group/aui-modal z-50 flex h-125 max-h-(--available-height) " \
                      "w-100 max-w-[calc(100vw-2rem)] flex-col gap-0 overflow-clip overscroll-contain rounded-xl border-0 " \
                      "bg-popover p-0 text-popover-foreground antialiased shadow-[0_16px_48px_-24px_rgb(0_0_0/0.25)] " \
                      "ring-1 ring-foreground/10 outline-none transition-none ease-[cubic-bezier(0.32,0.72,0,1)] " \
                      "dark:shadow-[0_16px_48px_-24px_rgb(0_0_0/0.6)] " \
                      "data-open:animate-in data-open:fade-in-0 data-open:zoom-in-95 data-open:slide-in-from-bottom-2 " \
                      "data-open:duration-300 data-closed:animate-out data-closed:fade-out-0 data-closed:zoom-out-95 " \
                      "data-closed:slide-out-to-bottom-2 data-closed:duration-200 motion-reduce:animate-none"
      element :content, "relative flex h-full min-h-0 flex-1 flex-col"
      element :handle, "community-assistant-ui-assistant-modal-handle absolute start-0 top-0 z-10 size-6 cursor-nwse-resize " \
                       "touch-none rounded-ss-xl border-s-2 border-t-2 border-transparent transition-colors outline-none " \
                       "group-hover/aui-modal:border-foreground/15 hover:border-foreground/40 focus-visible:border-ring " \
                       "motion-reduce:transition-none rtl:cursor-nesw-resize"
      element :header, "flex h-11 shrink-0 items-center gap-2 border-b border-foreground/10 ps-3.5 pe-2"
      element :title, "min-w-0 flex-1 truncate text-[13px] font-medium outline-none"
      element :actions, "flex shrink-0 items-center gap-0.5"
      element :threads, "size-7 rounded-md p-0 text-muted-foreground hover:text-foreground aria-pressed:bg-muted " \
                        "aria-pressed:text-foreground"
      element :new, "size-7 rounded-md p-0 text-muted-foreground hover:text-foreground"
      element :action_icon, "size-3.5"
      element :body, "relative min-h-0 flex-1"
      element :thread, "h-full"
      element :list, "absolute inset-0 overflow-y-auto bg-popover p-2"
    end
  end
end
