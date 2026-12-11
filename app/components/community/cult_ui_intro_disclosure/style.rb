# frozen_string_literal: true

module Community
  module CultUiIntroDisclosure
    # The intro disclosure's classes. The root takes no room in the page:
    # the tour shows only in Poetry's dialog and drawer, in the top layer.
    # The dialog is 64rem wide with no padding, its two columns the step
    # tabs and controls on the left and the step's picture on the right;
    # the drawer stacks the same parts in one column 768 px wide at most.
    # A picture's pane stays dark in both schemes. The dialog's header,
    # the drawer's height, its hidden header and the motion live in the
    # item's stylesheet.
    class Style < Poetry::Core::Style
      base "absolute"

      element :dialog_content, "max-w-[calc(100dvw-2rem)] gap-0 overflow-hidden p-0 sm:max-w-5xl"
      element :band, "border-b bg-muted px-6 pt-4 pb-6"
      element :band_progress, "w-full"
      element :body, "grid h-full grid-cols-2"
      element :aside, "p-2 pr-[18px]"
      element :column, "mx-auto flex h-full max-w-3xl flex-col"
      element :tabs_frame, "flex-1 px-2 py-3"
      element :tabs, "flex flex-col items-center justify-center space-y-2 px-1"
      element :tab, "relative flex w-full cursor-pointer flex-col items-start rounded-lg px-4 py-2 text-left outline-none " \
                    "focus-visible:ring-[3px] focus-visible:ring-ring/50 data-active:border data-active:border-border " \
                    "data-active:bg-muted not-data-active:hover:bg-muted/70"
      element :tab_title, "mb-1 block text-sm font-medium"
      element :tab_description, "line-clamp-2 hidden text-xs text-muted-foreground md:block"
      element :check, "absolute top-2 right-2"
      element :check_dot, "flex rounded-full bg-primary p-1"
      element :check_icon, "size-2 text-primary-foreground"
      element :block, "mt-6 space-y-4"
      element :actions, ""
      element :action, "px-2"
      element :spacer, "h-10"
      element :action_link, "w-full"
      element :action_button, "w-full rounded-full"
      element :action_label, "flex items-center gap-2"
      element :action_icon, "size-4"
      element :nav, "flex items-center justify-between pr-4"
      element :moves, "space-x-2"
      element :skip, "rounded-full text-muted-foreground hover:bg-card"
      element :previous, "rounded-full hover:bg-transparent"
      element :next, "rounded-full"
      element :next_label, ""
      element :done_label, ""
      element :remember, "flex items-center space-x-2 px-4 pb-4"
      element :foot_remember, "flex items-center space-x-2"
      element :remember_label, "text-sm text-muted-foreground"
      element :stage, "relative min-w-0"
      element :preview, "relative h-full w-full overflow-hidden rounded-sm rounded-tl-xl ring-2 ring-border ring-offset-8 " \
                        "ring-offset-background"
      element :media, "dark relative h-full w-full bg-background"
      element :rise, "h-full max-h-[700px] w-full"
      element :image, "absolute inset-0 size-full object-cover"
      element :video, "h-full w-full object-cover"
      element :scrim, "absolute inset-0 bg-linear-to-t from-background/80 to-transparent"
      element :caption, "absolute right-0 bottom-0 left-0 p-6"
      element :caption_title, "mb-2 text-2xl font-semibold text-foreground"
      element :caption_text, "hidden text-foreground md:block"
      element :plain, "flex h-full items-center justify-center p-6"
      element :plain_words, "text-center"
      element :plain_title, "mb-2 text-2xl font-semibold text-primary"
      element :plain_text, "text-muted-foreground"
      element :frame, "mx-auto flex h-full min-h-0 w-full max-w-3xl flex-col"
      element :head, "flex shrink-0 flex-col gap-0.5 space-y-4 p-4 pb-4 text-left md:gap-1.5"
      element :head_progress, "mb-4"
      element :heading, "font-semibold text-foreground"
      element :title, ""
      element :scroller, "min-h-0 flex-1 overflow-y-auto"
      element :sheet, "space-y-4 p-4"
      element :grid, "mb-6 grid grid-cols-2 gap-2"
      element :window, "overflow-hidden rounded-lg ring-2 ring-border ring-offset-8 ring-offset-background"
      element :card, "space-y-4 rounded-lg border p-3"
      element :card_text, "text-muted-foreground"
      element :card_link, "w-full"
      element :card_button, "w-full"
      element :foot, "p-4"
      element :foot_nav, "mb-4 flex items-center justify-between"
    end
  end
end
