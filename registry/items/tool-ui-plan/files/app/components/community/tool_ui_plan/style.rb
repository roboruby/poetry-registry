# frozen_string_literal: true

module Community
  module ToolUiPlan
    # Style dictionary for the plan card: a muted panel holding the count,
    # the bar and the todo list; round status markers on a connector line;
    # disclosures that tint while open.
    class Style < Poetry::Core::Style
      base "isolate w-full min-w-0 max-w-xl"

      # The original's card is tighter than Poetry's (gap-4 py-4, its body
      # px-4) and its title medium on a 20px line; the title is reached
      # through its slot, since the card's title slot takes no classes.
      element :card, "w-full min-w-0 gap-4 py-4 [&_[data-slot=card-title]]:leading-5 " \
                     "[&_[data-slot=card-title]]:font-medium [&_[data-slot=card-title]]:text-pretty"
      element :content, "min-w-0 px-4"
      element :done, "mt-0.5 size-5 shrink-0 text-success"
      element :panel, "min-w-0 rounded-lg bg-muted/70 px-6 py-4"
      element :panel_compact, "min-w-0"
      element :count, "mb-2 text-sm text-muted-foreground"
      element :bar, "relative mb-3 h-1.5 overflow-hidden rounded-full bg-muted"
      element :fill, "h-full rounded-full bg-primary transition-all duration-500 " \
                     "shadow-[inset_0_1px_0_rgb(255_255_255/0.3),0_1px_2px_rgb(0_0_0/0.2)]"
      element :fill_done, "h-full rounded-full bg-linear-to-r from-success via-success/85 to-success/70 transition-all duration-500 " \
                          "shadow-[inset_0_1px_0_rgb(255_255_255/0.3),0_1px_2px_rgb(0_0_0/0.2)] " \
                          "motion-safe:animate-[community-tool-ui-plan-fade_500ms_ease-out_both]"
      element :glow, "pointer-events-none absolute inset-0 rounded-full opacity-0 shadow-[0_0_20px_var(--color-success)] " \
                     "motion-safe:animate-[community-tool-ui-plan-celebrate_1s_ease-in-out]"
      element :list, "mt-4 min-w-0 space-y-1"
      element :list_compact, "mt-0 min-w-0 space-y-1"
      element :todo, "relative -mx-2 flex cursor-default items-start gap-3 rounded-md px-2 py-1.5 " \
                     "motion-safe:animate-[community-tool-ui-plan-enter_300ms_ease-out_backwards]"
      element :todo_detail, "relative -mx-2 min-w-0 cursor-default rounded-md " \
                            "motion-safe:animate-[community-tool-ui-plan-enter_300ms_ease-out_backwards]"
      element :connector, "absolute top-6 left-5 h-[calc(100%+0.25rem)] w-px bg-border"
      element :marker, "relative z-10"
      element :icon_pending, "flex size-6 shrink-0 items-center justify-center rounded-full border border-border bg-card"
      # No halo: the original asks for one in a colour form its theme cannot
      # read, so its page shows the plain ringed spinner.
      element :icon_in_progress, "flex size-6 shrink-0 items-center justify-center rounded-full border border-border bg-card"
      element :spinner, "size-5 text-primary motion-safe:animate-spin"
      element :icon_completed, "flex size-6 shrink-0 items-center justify-center rounded-full border border-primary bg-primary shadow-sm " \
                               "motion-safe:animate-[community-tool-ui-plan-pop_300ms_ease-out_both]"
      element :check, "size-4 stroke-3 text-primary-foreground motion-safe:animate-[community-tool-ui-plan-pop_200ms_ease-out_75ms_both]"
      element :icon_cancelled, "flex size-6 shrink-0 items-center justify-center rounded-full border border-destructive bg-destructive shadow-sm " \
                               "motion-safe:animate-[community-tool-ui-plan-pop_300ms_ease-out_both]"
      element :cross, "size-4 stroke-3 text-white motion-safe:animate-[community-tool-ui-plan-pop_200ms_ease-out_75ms_both]"
      element :label, "text-sm leading-6 font-medium break-words text-muted-foreground"
      element :label_active, "community-tool-ui-plan-shimmer text-sm leading-6 font-medium break-words text-foreground"
      element :body, "min-w-0 flex-1"
      element :disclosure, "min-w-0 rounded-md transition-all duration-200 data-open:bg-primary/5 data-open:backdrop-blur-[2px]"
      element :trigger, "group/todo flex w-full cursor-default items-start gap-3 rounded-md px-2 py-1.5 text-left " \
                        "outline-none focus-visible:ring-2 focus-visible:ring-ring"
      element :chevron, "mt-0.5 size-4 shrink-0 rotate-90 text-muted-foreground/50 transition-transform duration-300 " \
                        "ease-[cubic-bezier(0.34,1.56,0.64,1)] group-hover/todo:text-muted-foreground " \
                        "group-aria-expanded/todo:[transform:rotateY(180deg)] motion-reduce:transition-none"
      element :panel_body, "min-w-0 transition-[opacity,translate] duration-150 data-starting-style:-translate-y-1 data-starting-style:opacity-0 " \
                           "data-ending-style:-translate-y-1 data-ending-style:opacity-0 motion-reduce:transition-none"
      element :description, "min-w-0 pr-2 pb-1.5 pl-11 text-sm text-pretty break-words text-muted-foreground"
      element :more, "mt-1"
      element :more_header, "flex"
      element :more_trigger, "flex cursor-default items-start justify-start gap-2 rounded-md py-1 text-sm font-normal text-muted-foreground " \
                             "outline-none hover:text-primary focus-visible:ring-2 focus-visible:ring-ring"
      element :more_icon, "mt-0.5 size-4 shrink-0 text-muted-foreground/70"
      element :more_list, "-mx-2 space-y-2 px-2 pt-2"
    end
  end
end
