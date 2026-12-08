# frozen_string_literal: true

module Community
  module ToolUiCodeDiff
    # Style dictionary for the code diff: a bordered card, a quiet header,
    # and a mono table whose added rows take the theme's success green and
    # removed rows its destructive red, the words that changed inside a
    # line a deeper tint of the same; syntax colours read from the code-block
    # syntax palette the root opts into with cn-code-block-code.
    class Style < Poetry::Core::Style
      base "cn-code-block-code group/tool-ui-code-diff flex w-full min-w-0 flex-col gap-3"

      element :card, "overflow-hidden rounded-lg border bg-card text-card-foreground shadow-xs"
      element :header, "flex items-center justify-between gap-2 border-b bg-card px-4 py-2"
      element :label, "flex min-w-0 items-center gap-1"
      element :language, "shrink-0 text-sm text-muted-foreground"
      element :bullet, "text-muted-foreground/50"
      element :filename, "truncate text-sm font-medium text-foreground"
      element :counts, "ms-auto shrink-0 font-mono text-xs tabular-nums"
      element :added, "text-success"
      element :removed, "text-destructive"
      element :copy, "size-7 text-muted-foreground"
      element :icon_stack, "relative flex size-4 items-center justify-center"
      element :icon_copy, "absolute inset-0 m-auto transition-all duration-200 motion-reduce:transition-none " \
                          "[[data-copied]_&]:scale-0 [[data-copied]_&]:opacity-0"
      element :icon_check, "absolute inset-0 m-auto scale-0 text-success opacity-0 transition-all duration-200 " \
                           "motion-reduce:transition-none [[data-copied]_&]:scale-100 [[data-copied]_&]:opacity-100"
      element :content, "overflow-x-auto overflow-y-clip text-sm outline-none focus-visible:ring-3 focus-visible:ring-ring/50 " \
                        "group-data-collapsed/tool-ui-code-diff:max-h-[200px]"
      element :table, "min-w-full border-collapse font-mono leading-5 " \
                      "[&_:is(.k,.kd,.kn,.kp,.kr,.kt,.kv)]:text-(--syntax-keyword) " \
                      "[&_:is(.kc,.l,.ld,.m,.mb,.mf,.mh,.mi,.il,.mo,.mx)]:text-(--syntax-constant) " \
                      "[&_:is(.sb,.bp,.ne,.nl,.py,.nv,.vc,.vg,.vi,.vm,.o,.ow)]:text-(--syntax-constant) " \
                      "[&_:is(.s,.sa,.sc,.dl,.sd,.s2,.se,.sh,.sx,.s1,.ss)]:text-(--syntax-string) " \
                      "[&_:is(.nb,.nc,.no,.nn)]:text-(--syntax-entity) " \
                      "[&_:is(.na,.nt,.sr)]:text-(--syntax-markup) " \
                      "[&_:is(.nd,.nf,.fm)]:text-(--syntax-function) " \
                      "[&_:is(.c,.ch,.cd,.cm,.cp,.cpf,.c1,.cs)]:text-(--syntax-comment)"
      element :number, "w-px select-none whitespace-nowrap px-3 text-end align-top text-muted-foreground tabular-nums"
      element :number_context, ""
      element :number_add, "bg-success/20 text-success"
      element :number_del, "bg-destructive/20 text-destructive"
      element :number_empty, "bg-muted/50"
      element :code, "whitespace-pre ps-3 pe-6 align-top"
      element :code_context, ""
      element :code_add, "bg-success/10 shadow-[inset_2px_0_0_var(--success)]"
      element :code_del, "bg-destructive/10 shadow-[inset_2px_0_0_var(--destructive)]"
      element :code_empty, "bg-muted/50"
      # A mark is as deep as the syntax colours allow: each still reads at
      # 4.5:1 on it, all but the comment grey in the dark scheme.
      element :word_add, "bg-success/20 dark:bg-success/12"
      element :word_del, "bg-destructive/10"
      element :word_start, "rounded-s-[3px]"
      element :word_end, "rounded-e-[3px]"
      element :split_edge, "border-s"
      element :gap, "bg-muted/60 text-xs text-muted-foreground"
      element :gap_icon, "size-3.5"
      element :gap_text, "py-1 ps-3 font-sans"
      element :gap_line, "inline-flex items-center gap-2"
      element :gap_buttons, "inline-flex items-center gap-0.5 align-middle"
      element :gap_button, "inline-flex size-6 cursor-pointer items-center justify-center rounded-md text-muted-foreground transition-colors " \
                           "hover:bg-accent hover:text-accent-foreground focus-visible:outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50"
      element :gap_all, "cursor-pointer rounded-md px-1.5 py-0.5 font-medium text-foreground underline-offset-4 hover:underline " \
                        "focus-visible:outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50"
      element :toggle, "w-full rounded-none border-t font-normal text-muted-foreground"
      element :when_collapsed, "hidden items-center gap-1 group-data-collapsed/tool-ui-code-diff:inline-flex"
      element :when_expanded, "inline-flex items-center gap-2 group-data-collapsed/tool-ui-code-diff:hidden"
    end
  end
end
