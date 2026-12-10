# frozen_string_literal: true

module Community
  module CultUiChoicePoll
    # The poll's classes: a column of rounded, bordered option rows whose
    # look follows their data-state (idle, selected with a primary border
    # and tint, voted muted), an indicator that fills with the primary
    # colour and shows its check while chosen, and a bar behind each row
    # that grows to the option's share while the root shows the results.
    class Style < Poetry::Core::Style
      base "group/cult-ui-choice-poll flex flex-col gap-4"

      element :header, "flex flex-col gap-1"
      element :title, "font-semibold tracking-tight"
      element :description, "text-muted-foreground text-sm"
      element :form, "contents"

      element :options, "flex flex-col"
      element :option, "group/cult-ui-choice-poll-option relative flex w-full cursor-pointer items-center gap-3 " \
                       "rounded-xl border text-left transition-all duration-200 ease-out " \
                       "focus-visible:ring-ring focus-visible:ring-2 focus-visible:ring-offset-2 focus-visible:outline-none " \
                       "disabled:cursor-not-allowed disabled:opacity-50 " \
                       "data-[state=idle]:border-border data-[state=idle]:bg-background " \
                       "data-[state=idle]:hover:border-primary/50 data-[state=idle]:hover:bg-accent/50 " \
                       "data-[state=selected]:border-primary data-[state=selected]:bg-primary/5 data-[state=selected]:shadow-sm " \
                       "data-[state=selected]:hover:border-primary data-[state=selected]:hover:bg-primary/10 " \
                       "data-[state=voted]:border-border data-[state=voted]:bg-muted/30"
      element :progress, "absolute inset-y-0 left-0 w-0 rounded-l-xl bg-primary/10 transition-all duration-500 ease-out " \
                         "group-data-[selected]/cult-ui-choice-poll-option:bg-primary/15 " \
                         "group-data-[results]/cult-ui-choice-poll:w-[var(--cult-ui-choice-poll-percentage)]"
      element :content, "relative z-10 flex w-full items-center gap-3"
      element :indicator, "flex size-5 shrink-0 items-center justify-center border-2 border-muted-foreground/30 bg-background " \
                          "transition-all duration-200 ease-out " \
                          "group-data-[state=selected]/cult-ui-choice-poll-option:border-primary " \
                          "group-data-[state=selected]/cult-ui-choice-poll-option:bg-primary " \
                          "group-data-[state=selected]/cult-ui-choice-poll-option:text-primary-foreground " \
                          "group-data-[state=voted]/cult-ui-choice-poll-option:bg-muted"
      element :check, "hidden size-3 stroke-[3px] group-data-[selected]/cult-ui-choice-poll-option:block"
      element :text, "flex min-w-0 flex-1 flex-col gap-0.5"
      element :label, "flex-1 font-medium"
      element :option_description, "text-muted-foreground text-xs"
      element :percentage, "text-muted-foreground min-w-[3ch] text-right text-sm font-medium tabular-nums"

      element :footer, "text-muted-foreground flex items-center justify-between text-sm"
      element :voted, "text-primary flex items-center gap-1.5"
      element :voted_icon, "size-3.5"
      element :submit, "pt-2"
      element :button, "w-full"
    end
  end
end
