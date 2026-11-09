# frozen_string_literal: true

module Community
  module AssistantUiElementsQuestionFlow
    # The original's classes over the shared surfaces. The root's gap keys on
    # data-display (the display rendering spaces its steps wider); Back's
    # completing look keys on its disabled flag, which the controller sets.
    class Style < Poetry::Core::Style
      S = Community::AssistantUiElementsSurfacesHelper

      base "#{S::PAPER} flex w-full max-w-sm flex-col rounded-2xl p-2 gap-3 data-[display=true]:gap-5"

      element :answer, "flex flex-col gap-0.5 px-2 py-1"
      element :answer_question, "text-muted-foreground text-xs leading-4"
      element :answer_labels, "text-foreground/80 text-[13.5px] leading-5 break-words"
      element :display_step, "flex flex-col gap-3"
      element :display_header, "flex flex-col gap-0.5 px-2 pt-1"
      element :step, "contents"
      element :header, "flex flex-col gap-0.5 px-2"
      element :question, "text-[13.5px] leading-5 font-medium"
      element :description, "text-muted-foreground text-xs leading-4"
      element :toolbar, "flex items-center justify-between gap-3 px-2 pt-1"
      element :counter, "#{S::MONO} text-muted-foreground tabular-nums"
      element :back, "#{S::GHOST_BUTTON} h-7 px-2.5 text-xs font-medium disabled:cursor-default disabled:opacity-40"
      element :progress, "bg-foreground/[0.08] inset-ring-border mx-2 h-[3px] overflow-hidden rounded-full inset-ring " \
                         "forced-colors:outline"
      element :progress_fill, "bg-foreground/80 h-full transition-[width] duration-200 forced-color-adjust-none " \
                              "motion-reduce:transition-none"
      # The original's override on each composed option list.
      element :list, "max-w-none border-0 bg-transparent p-0 dark:bg-transparent"
    end
  end
end
