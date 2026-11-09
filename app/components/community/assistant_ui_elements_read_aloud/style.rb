# frozen_string_literal: true

module Community
  module AssistantUiElementsReadAloud
    # The original's card, word, control and progress classes.
    class Style < Poetry::Core::Style
      base "group/read-aloud bg-background border border-border/60 dark:bg-popover flex w-full max-w-sm flex-col gap-3 rounded-2xl p-3.5"

      element :words, "text-[13.5px] leading-relaxed"
      element :word, "transition-colors duration-200 motion-reduce:transition-none " \
                     "data-[state=spoken]:text-muted-foreground " \
                     "data-[state=current]:text-foreground/95 data-[state=current]:rounded data-[state=current]:bg-chart-2/12 " \
                     "data-[state=upcoming]:text-foreground/70"
      element :controls, "flex items-center gap-2.5"
      element :form, "contents"
      element :toggle, "bg-foreground/[0.06] size-8 shrink-0"
      element :play_icon, "size-3.5 shrink-0 translate-x-px group-data-[playing=true]/read-aloud:hidden"
      element :pause_icon, "hidden size-3.5 shrink-0 group-data-[playing=true]/read-aloud:block"
      element :progress, "bg-foreground/[0.08] inset-ring-border h-[3px] min-w-0 flex-1 overflow-hidden rounded-full inset-ring forced-colors:outline"
      element :fill, "block h-full rounded-full bg-chart-2 transition-[width] duration-200 ease-linear forced-color-adjust-none motion-reduce:transition-none"
      element :time, "text-muted-foreground shrink-0 tabular-nums"
      element :rate, "text-muted-foreground hover:text-foreground/90 shrink-0 rounded-full px-2 py-1 tabular-nums transition-colors"
      element :volume, "text-foreground/25 size-3.5 shrink-0"
    end
  end
end
