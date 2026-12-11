# frozen_string_literal: true

module Community
  module CultUiFeaturePoll
    # The poll's classes: a column of rounded, bordered option rows whose
    # look follows their data-state (idle on the page's background, selected
    # with a primary border and tint, voted muted), an indicator that fills
    # with the primary colour and shows its check while chosen, a bar behind
    # each row and a small track beside the percentage, both as wide as the
    # option's share while the root shows the results.
    class Style < Poetry::Core::Style
      base "group/cult-ui-feature-poll flex flex-col gap-4"

      element :header, "flex flex-col gap-1"
      element :title, "text-lg font-semibold tracking-tight"
      element :description, "text-muted-foreground text-sm"
      element :form, "contents"

      element :options, "flex flex-col gap-2"
      element :option, "group/cult-ui-feature-poll-option relative flex w-full cursor-pointer items-center gap-3 " \
                       "rounded-xl border p-4 text-left transition-all duration-200 ease-out " \
                       "focus-visible:ring-ring focus-visible:ring-2 focus-visible:ring-offset-2 focus-visible:outline-none " \
                       "disabled:cursor-not-allowed disabled:opacity-50 " \
                       "data-[state=idle]:border-border data-[state=idle]:bg-background " \
                       "data-[state=idle]:hover:border-primary/50 data-[state=idle]:hover:bg-accent/50 " \
                       "data-[state=selected]:border-primary data-[state=selected]:bg-primary/5 data-[state=selected]:shadow-sm " \
                       "data-[state=selected]:hover:border-primary data-[state=selected]:hover:bg-primary/10 " \
                       "data-[state=voted]:border-border data-[state=voted]:bg-muted/30 data-[state=voted]:cursor-default"
      element :progress, "absolute inset-y-0 left-0 w-0 rounded-l-xl bg-muted/50 transition-all duration-500 ease-out " \
                         "group-data-[selected]/cult-ui-feature-poll-option:bg-primary/10 " \
                         "group-data-[results]/cult-ui-feature-poll:w-[var(--cult-ui-feature-poll-percentage)]"
      element :content, "relative z-10 flex w-full items-center gap-3"
      element :indicator, "flex size-5 shrink-0 items-center justify-center border-2 border-muted-foreground/30 bg-background " \
                          "transition-all duration-200 ease-out " \
                          "group-data-[state=selected]/cult-ui-feature-poll-option:border-primary " \
                          "group-data-[state=selected]/cult-ui-feature-poll-option:bg-primary " \
                          "group-data-[state=selected]/cult-ui-feature-poll-option:text-primary-foreground " \
                          "group-data-[state=voted]/cult-ui-feature-poll-option:bg-muted"
      element :check, "hidden size-3 stroke-[3px] group-data-[selected]/cult-ui-feature-poll-option:block"
      element :text, "flex min-w-0 flex-1 flex-col gap-0.5"
      element :label, "flex-1 font-medium"
      element :option_description, "text-muted-foreground text-xs"
      element :percentage, "text-muted-foreground min-w-[3ch] text-right text-sm font-medium tabular-nums"
      element :track, "h-1.5 w-16 shrink-0 overflow-hidden rounded-full bg-muted"
      element :track_fill, "block h-full w-0 rounded-full bg-muted-foreground/30 transition-all duration-500 ease-out " \
                           "group-data-[selected]/cult-ui-feature-poll-option:bg-primary " \
                           "group-data-[results]/cult-ui-feature-poll:w-[var(--cult-ui-feature-poll-percentage)]"

      element :footer, "text-muted-foreground flex items-center justify-between text-sm"
      element :voted, "text-primary flex items-center gap-1.5"
      element :voted_icon, "size-3.5"
      element :submit, "pt-2"
      element :button, "w-full"
    end
  end
end
