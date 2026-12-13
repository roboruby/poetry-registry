# frozen_string_literal: true

module Community
  module KiboUiCalendar
    # The calendar's classes: a column holding the date row (two pickers
    # and two arrows, 12px in), the weekday row (short names at the right
    # of their column, muted and small) and the weeks, each a row of seven
    # square cells ruled above and between, days outside the month on the
    # secondary fill. A day lists the features that end on it: a round dot
    # in the status colour and the name, cut short where it does not fit.
    class Style < Poetry::Core::Style
      base "relative flex flex-col"

      element :date, "flex items-center justify-between gap-2 p-3"
      element :pickers, "flex min-w-0 items-center gap-1 " \
                        "[&_[data-slot=combobox-trigger]]:font-medium [&_[data-slot=combobox-trigger]]:capitalize"
      element :picker, "min-w-0"
      element :picker_width, "w-40 max-w-full"
      element :option, "capitalize"
      element :pagination, "flex shrink-0 items-center gap-2"

      element :header, "grid grid-cols-7"
      element :weekday, "p-3 text-right text-xs text-muted-foreground"
      element :week, "grid grid-cols-7"
      element :cell, "relative aspect-square overflow-hidden border-t border-r last:border-r-0"
      element :outside, "relative h-full w-full bg-secondary p-1 text-xs text-muted-foreground"
      element :day, "relative flex h-full w-full flex-col gap-1 p-1 text-xs text-muted-foreground"
      element :item, "flex items-center gap-2"
      element :dot, "h-2 w-2 shrink-0 rounded-full"
      element :name, "truncate"
      element :more, "block text-xs text-muted-foreground"
    end
  end
end
