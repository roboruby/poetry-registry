# frozen_string_literal: true

module Community
  module CultUiAiInstructions
    # Style dictionary: the ghost trigger with its count disc, the 20rem
    # panel with no padding of its own, the rows (a square, a title and a
    # two-line description; an accent row while active), the hover preview,
    # the footer row and the dialog's form.
    class Style < Poetry::Core::Style
      base "inline-flex"

      element :trigger, "gap-1.5 data-active:text-foreground"
      element :trigger_icon, "size-3.5"
      element :count, "bg-primary text-primary-foreground inline-flex size-4 items-center justify-center rounded-full " \
                      "text-[0.625rem] leading-none"

      element :panel, "w-80 gap-0 p-0"
      element :command, "rounded-lg [&_[data-slot=command-list]]:max-h-64"
      element :group, "cult-ui-ai-instructions-group"

      element :item, "cursor-pointer items-start gap-3 py-2 data-[state=active]:bg-accent " \
                     "[&>[data-slot=command-item-text]]:flex-1 [&>[data-slot=command-item-text]]:items-start " \
                     "[&>[data-slot=command-item-text]]:gap-3"
      element :checkbox, "border-muted-foreground/30 mt-0.5 flex size-4 shrink-0 items-center justify-center rounded-t-lg " \
                         "border group-data-[state=active]/command-item:border-primary " \
                         "group-data-[state=active]/command-item:bg-primary " \
                         "group-data-[state=active]/command-item:text-primary-foreground"
      element :check, "hidden size-3 stroke-[2.5px] text-current group-data-[state=active]/command-item:block"
      element :text, "flex min-w-0 flex-1 flex-col gap-0.5"
      element :title, "text-foreground text-xs font-medium"
      element :description, "text-muted-foreground line-clamp-2 text-xs"

      element :preview_root, "contents"
      element :preview_trigger, "absolute inset-0"
      element :preview, "w-72"
      element :preview_body, "flex flex-col gap-2"
      element :preview_head, "flex flex-col gap-1"
      element :preview_title, "font-medium"
      element :preview_description, "text-muted-foreground text-xs"
      element :preview_box, "bg-muted/50 rounded-md p-2"
      element :preview_text, "text-muted-foreground text-xs whitespace-pre-wrap"
      element :custom, "text-muted-foreground text-[0.625rem]"

      element :footer, "border-t p-1"
      element :create, "text-muted-foreground hover:text-accent-foreground h-auto w-full cursor-pointer justify-start " \
                       "gap-2 rounded-sm px-2 py-1.5 font-normal"
      element :create_icon, "size-3.5"

      element :dialog, "sm:max-w-md"
      element :form, "flex flex-col gap-4 [&_[data-slot=field]]:gap-2 [&_[data-slot=field-label]]:text-xs"
      element :textarea, "min-h-24 resize-none"
    end
  end
end
