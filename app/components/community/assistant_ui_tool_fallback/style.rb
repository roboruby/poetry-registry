# frozen_string_literal: true

module Community
  module AssistantUiToolFallback
    # Style dictionary for the tool-call fallback: a quiet muted trigger row
    # (status icon, label with the tool name bold, duration, a chevron that
    # turns down while open), a panel that grows to its measured height and
    # fades its body in, muted code boxes for the arguments and the result,
    # and the approval controls beneath them.
    class Style < Poetry::Core::Style
      base "group/tool-fallback w-full min-w-0"

      element :trigger, "flex w-fit max-w-full origin-left items-center gap-2 py-1.5 text-sm text-muted-foreground " \
                        "transition-[color,scale] outline-none hover:text-foreground active:scale-[0.98] " \
                        "focus-visible:rounded-sm focus-visible:ring-[3px] focus-visible:ring-ring/50 motion-reduce:transition-none"
      element :icon, "size-4 shrink-0"
      element :icon_running, "size-4 shrink-0 animate-spin [animation-duration:0.6s] motion-reduce:animate-none"
      element :label, "inline-block min-w-0 text-start leading-none wrap-anywhere"
      element :label_running, "community-assistant-ui-tool-fallback-shimmer inline-block min-w-0 text-start leading-none wrap-anywhere"
      element :label_cancelled, "inline-block min-w-0 text-start leading-none wrap-anywhere text-muted-foreground line-through"
      element :duration, "text-xs text-muted-foreground tabular-nums"
      element :chevron, "size-4 shrink-0 -rotate-90 transition-transform duration-200 ease-[cubic-bezier(0.32,0.72,0,1)] " \
                        "motion-reduce:transition-none group-data-open/tool-fallback:rotate-0"
      element :content, "group/tool-fallback-content relative h-(--collapsible-panel-height) overflow-hidden text-sm outline-none " \
                        "transition-[height] duration-200 ease-[cubic-bezier(0.32,0.72,0,1)] data-starting-style:h-0 " \
                        "data-ending-style:h-0 data-ending-style:pointer-events-none motion-reduce:transition-none"
      element :body, "flex flex-col gap-2 ps-6 pt-1 pb-2 transition-[opacity,filter,translate] duration-200 " \
                     "ease-[cubic-bezier(0.32,0.72,0,1)] group-data-starting-style/tool-fallback-content:-translate-y-1 " \
                     "group-data-starting-style/tool-fallback-content:opacity-0 group-data-starting-style/tool-fallback-content:blur-[2px] " \
                     "group-data-ending-style/tool-fallback-content:-translate-y-1 group-data-ending-style/tool-fallback-content:opacity-0 " \
                     "group-data-ending-style/tool-fallback-content:blur-[2px] motion-reduce:transition-none"
      element :error, ""
      element :error_header, "font-semibold text-muted-foreground"
      element :error_reason, "break-words whitespace-pre-line text-muted-foreground"
      element :args, ""
      element :args_cancelled, "opacity-60"
      element :code, "rounded-md bg-muted/50 p-2.5 text-xs break-words whitespace-pre-wrap text-foreground/90"
      element :result, ""
      element :result_header, "text-xs font-medium text-muted-foreground"
      element :result_code, "mt-1 rounded-md bg-muted/50 p-2.5 text-xs break-words whitespace-pre-wrap text-foreground/90"
      element :approval, "flex flex-col gap-2 pt-1 outline-none"
      element :approval_questions, "flex flex-col gap-3 pt-1 outline-none"
      element :form, "flex flex-col gap-2"
      element :form_questions, "flex flex-col gap-3"
      element :prompt, "whitespace-pre-line text-foreground"
      element :row, "flex flex-wrap items-center gap-2"
      element :column, "flex flex-col items-stretch gap-2"
      element :answer, "flex w-full flex-col items-start gap-2"
      element :pressable, "active:scale-[0.98]"
      element :choice, "active:scale-[0.98] aria-pressed:border-primary! aria-pressed:bg-primary! " \
                       "aria-pressed:text-primary-foreground! aria-pressed:hover:bg-primary/90!"
      element :choice_described, "h-auto! flex-col items-start! gap-0.5! py-2! text-start whitespace-normal! active:scale-[0.98] " \
                                 "aria-pressed:border-primary! aria-pressed:bg-primary! aria-pressed:text-primary-foreground! " \
                                 "aria-pressed:hover:bg-primary/90!"
      element :option_described, "h-auto! flex-col items-start! gap-0.5! py-2! text-start whitespace-normal! active:scale-[0.98]"
      element :option_description, "text-xs font-normal opacity-80"
      element :question, "flex flex-col gap-2"
      element :question_prompt, "whitespace-pre-line text-foreground"
      element :question_header, "me-1.5 text-xs font-medium text-muted-foreground uppercase"
      element :approval_error, "text-xs whitespace-pre-line text-destructive"
      element :confirm, "flex flex-col gap-2 pt-1 outline-none"
      element :confirm_title, "font-semibold"
      element :confirm_description, "whitespace-pre-line text-muted-foreground"
      element :grants, "flex flex-col gap-1"
      element :grant, "rounded bg-muted px-1.5 py-0.5 text-xs"
      element :receipt, "flex flex-col gap-1.5 pt-1 outline-none"
      element :receipt_prompt, "whitespace-pre-line text-muted-foreground"
      element :receipt_label, "flex items-center gap-1.5"
      element :receipt_icon, "size-3.5 shrink-0 text-muted-foreground"
      element :receipt_outcome, "font-medium"
      element :muted, "text-muted-foreground"
      element :receipt_answer, "whitespace-pre-line"
      element :receipt_note, "whitespace-pre-line text-muted-foreground"
      element :dismiss_form, "hidden"
    end
  end
end
