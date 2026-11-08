# frozen_string_literal: true

module Community
  module ToolUiQuestionFlow
    # Style dictionary for the question flow: a bordered card with a step
    # label and segmented progress bar, a step body of option rows split by
    # separators that slides between steps, ghost Back and pill Next
    # buttons, and a softer receipt card summarising the answers.
    class Style < Poetry::Core::Style
      base "@container/question-flow flex w-full min-w-0 max-w-md flex-col gap-3 text-foreground"

      element :card, "flex w-full flex-col gap-4 rounded-2xl border bg-card p-5 shadow-xs"
      element :header, "flex flex-col gap-2"
      element :step_label, "text-xs font-medium uppercase tracking-wide text-muted-foreground"
      element :progress, "flex h-1.5 gap-1"
      element :segment, "relative flex-1 overflow-hidden rounded-full bg-muted"
      element :segment_fill, "absolute inset-0 origin-left scale-x-0 rounded-full bg-primary " \
                             "motion-safe:transition-transform motion-safe:duration-300 motion-safe:ease-in-out data-[filled]:scale-x-100"
      element :body, "relative mt-1"
      element :step, "flex flex-col gap-4 data-[exit]:pointer-events-none data-[exit]:absolute data-[exit]:inset-0 " \
                     "data-[enter=forward]:motion-safe:animate-[community-tool-ui-question-flow-in-forward_250ms_ease-in-out_both] " \
                     "data-[enter=backward]:motion-safe:animate-[community-tool-ui-question-flow-in-backward_250ms_ease-in-out_both] " \
                     "data-[exit=forward]:motion-safe:animate-[community-tool-ui-question-flow-out-forward_250ms_ease-in-out_forwards] " \
                     "data-[exit=backward]:motion-safe:animate-[community-tool-ui-question-flow-out-backward_250ms_ease-in-out_forwards]"
      element :heading, "flex flex-col gap-1"
      element :title, "text-lg font-semibold leading-tight"
      element :description, "text-sm text-muted-foreground"
      element :listbox, "flex flex-col px-1 outline-none"
      element :separator, "transition-opacity [@media(hover:hover)]:[&:has(+_:hover)]:opacity-0 [@media(hover:hover)]:[.peer:hover+&]:opacity-0"
      element :option, "peer group relative flex min-h-[50px] w-full cursor-pointer select-none items-center py-2 text-left text-base font-medium outline-none " \
                       "@md/question-flow:text-sm aria-disabled:pointer-events-none aria-disabled:opacity-50"
      element :highlight, "absolute inset-0 -mx-3 -my-0.5 rounded-xl bg-primary/5 opacity-0 transition-opacity group-hover:opacity-100 " \
                          "group-focus-visible:opacity-100 group-focus-visible:ring-2 group-focus-visible:ring-ring/50"
      element :option_body, "relative flex items-start gap-3"
      element :slot, "flex h-6 items-center"
      element :indicator, "flex size-4 shrink-0 items-center justify-center border-2 border-muted-foreground/50 motion-safe:transition-colors motion-safe:duration-200 " \
                          "group-aria-selected:border-primary group-aria-selected:bg-primary group-aria-selected:text-primary-foreground " \
                          "group-aria-selected:motion-safe:animate-[community-tool-ui-question-flow-pop_300ms_ease-out_both]"
      element :dot, "hidden size-2 rounded-full bg-current group-aria-selected:block"
      element :tick, "hidden size-3 group-aria-selected:block group-aria-selected:motion-safe:animate-[community-tool-ui-question-flow-pop_200ms_ease-out_75ms_both]"
      element :text, "flex flex-col text-left"
      element :label, "leading-6 text-pretty"
      element :option_description, "text-sm font-normal text-pretty text-muted-foreground"
      element :footer, "flex items-center justify-between pt-2"
      element :back, "gap-1 rounded-full text-muted-foreground"
      element :next, "ml-auto rounded-full"
      element :receipt_card, "flex w-full flex-col gap-3 rounded-2xl border bg-card/60 px-5 py-4 shadow-xs motion-safe:animate-[community-tool-ui-question-flow-receipt_300ms_ease-out_both]"
      element :receipt_header, "flex items-center justify-between gap-3"
      element :receipt_title, "text-base font-medium"
      element :complete, "flex items-center gap-1.5 text-xs font-medium text-success"
      element :summary, "flex flex-col"
      element :summary_item, "flex flex-col gap-0.5 text-sm motion-safe:animate-[community-tool-ui-question-flow-row_300ms_ease-out_both]"
      element :summary_label, "text-muted-foreground"
      element :summary_value, "font-medium"
    end
  end
end
