# frozen_string_literal: true

module Community
  module CultUiPollWidget
    # The poll's classes: a column of rounded, bordered option rows whose
    # look follows their data-state (idle, selected with a primary border
    # and tint, voted muted), an indicator that fills with the primary
    # colour and shows its check while chosen, and, once the frame is voted,
    # each row's percentage and the bar behind it. The submit button holds
    # two faces that trade places while the vote goes in.
    class Style < Poetry::Core::Style
      base "block"

      element :trigger, "gap-1.5"
      element :trigger_icon, "size-3.5"
      element :count, "bg-primary text-primary-foreground inline-flex min-w-4 items-center justify-center rounded-full px-1 " \
                      "text-[0.625rem] tabular-nums"
      element :popover, "w-80 overflow-hidden p-3"
      element :dialog, "overflow-hidden sm:max-w-md"

      element :content, "group/cult-ui-poll-widget-content relative flex flex-col outline-hidden"
      element :poll, "flex flex-col gap-3"
      element :question, "flex flex-col gap-1"
      element :title, "text-base font-semibold tracking-tight"
      element :description, "text-muted-foreground text-sm"

      element :options, "flex flex-col gap-2"
      element :option, "group/cult-ui-poll-widget-option relative flex w-full cursor-pointer items-center gap-3 " \
                       "rounded-lg border p-3 text-left transition-all duration-200 ease-out " \
                       "focus-visible:ring-ring focus-visible:ring-2 focus-visible:ring-offset-2 " \
                       "focus-visible:ring-offset-background focus-visible:outline-none " \
                       "disabled:cursor-not-allowed disabled:opacity-50 " \
                       "data-[state=idle]:border-border data-[state=idle]:bg-background " \
                       "data-[state=idle]:hover:border-primary/50 data-[state=idle]:hover:bg-accent/50 " \
                       "data-[state=selected]:border-primary data-[state=selected]:bg-primary/5 data-[state=selected]:shadow-sm " \
                       "data-[state=selected]:hover:border-primary data-[state=selected]:hover:bg-primary/10 " \
                       "data-[state=voted]:border-border data-[state=voted]:bg-muted/30"
      element :progress, "absolute inset-y-0 left-0 hidden w-(--cult-ui-poll-widget-percentage) rounded-l-lg bg-muted/50 " \
                         "group-data-[voted]/cult-ui-poll-widget-content:block " \
                         "group-data-[selected]/cult-ui-poll-widget-option:bg-primary/10"
      element :row, "relative z-10 flex w-full items-center gap-3"
      element :indicator, "flex size-4 shrink-0 items-center justify-center rounded-full border-2 border-muted-foreground/30 " \
                          "bg-background transition-all duration-200 ease-out " \
                          "group-data-[multiple]/cult-ui-poll-widget-content:rounded-sm " \
                          "group-data-[state=selected]/cult-ui-poll-widget-option:border-primary " \
                          "group-data-[state=selected]/cult-ui-poll-widget-option:bg-primary " \
                          "group-data-[state=selected]/cult-ui-poll-widget-option:text-primary-foreground " \
                          "group-data-[state=voted]/cult-ui-poll-widget-option:bg-muted"
      element :indicator_check, "hidden size-2.5 stroke-[3px] group-data-[selected]/cult-ui-poll-widget-option:block"
      element :icon, "text-muted-foreground shrink-0"
      element :label, "flex-1 text-sm font-medium"
      element :option_description, "text-muted-foreground block text-xs font-normal"
      element :percentage, "text-muted-foreground hidden min-w-[3ch] text-right text-xs font-medium tabular-nums " \
                           "group-data-[voted]/cult-ui-poll-widget-content:block"

      element :results, "text-muted-foreground flex items-center justify-between text-xs"
      element :total, "flex items-center gap-1.5"
      element :voted, "text-primary hidden items-center gap-1.5 group-data-[voted]/cult-ui-poll-widget-content:flex"
      element :results_icon, "size-3"

      element :submit, "flex group-data-[voted]/cult-ui-poll-widget-content:hidden"
      element :button, "group/cult-ui-poll-widget-submit overflow-hidden aria-disabled:pointer-events-none aria-disabled:opacity-50"
      element :button_full, "w-full"
      element :button_dialog, "min-w-[120px]"
      element :faces, "relative flex w-full items-center justify-center"
      element :face, "flex items-center justify-center gap-2"
      element :face_words, "group-data-[submitting]/cult-ui-poll-widget-submit:invisible " \
                           "group-data-[submitting]/cult-ui-poll-widget-submit:absolute " \
                           "group-data-[submitting]/cult-ui-poll-widget-submit:inset-0 " \
                           "group-data-[submitting]/cult-ui-poll-widget-submit:translate-y-5 " \
                           "group-data-[submitting]/cult-ui-poll-widget-submit:opacity-0"
      element :face_loading, "invisible absolute inset-0 -translate-y-5 opacity-0 " \
                             "group-data-[submitting]/cult-ui-poll-widget-submit:visible " \
                             "group-data-[submitting]/cult-ui-poll-widget-submit:static " \
                             "group-data-[submitting]/cult-ui-poll-widget-submit:translate-y-0 " \
                             "group-data-[submitting]/cult-ui-poll-widget-submit:opacity-100"
      element :spinner, "size-3.5 shrink-0 rounded-full border-2 border-current border-t-transparent"

      element :success, "flex h-full min-h-[120px] flex-col items-center justify-center"
      element :success_body, "flex flex-col items-center gap-2 text-center"
      element :check, "block"
      element :check_svg, "-mt-1"
      element :check_fill, "fill-primary/20"
      element :check_stroke, "stroke-primary"
      element :success_text, "space-y-1"
      element :success_title, "text-primary text-sm font-medium"
      element :success_description, "text-muted-foreground mx-auto max-w-xs text-xs text-pretty"
      element :success_choice, "text-muted-foreground text-xs"
      element :success_choice_label, "text-foreground font-medium"
      element :success_total, "text-muted-foreground pt-1 text-xs"

      element :form, "hidden"
    end
  end
end
