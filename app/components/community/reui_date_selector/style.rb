# frozen_string_literal: true

module Community
  module ReuiDateSelector
    # The original's classes. The root is a 470px column from the sm
    # breakpoint (full width below it), its rows 16px apart; the operator
    # tabs sit on a lighter muted track with regular-weight triggers, the
    # period tabs' triggers tighten below sm; the arrows are 34px ghost
    # buttons; the calendars share the row 20px apart, the second hidden
    # below md; each period grid scrolls 200px tall with its scrollbar in
    # a 12px gutter; a chosen grid button is the primary fill and one
    # inside a range the accent tint.
    class Style < Poetry::Core::Style
      base "flex w-full min-w-0 flex-col gap-4 sm:w-[470px]"

      element :header, "flex flex-wrap items-center gap-3"
      element :label, "text-sm font-medium"
      element :operators, "[&_[data-slot=tabs-list]]:bg-muted/80 [&_[data-slot=tabs-trigger]]:py-1 " \
                          "[&_[data-slot=tabs-trigger]]:font-normal"
      element :operators_locked, "[&_[data-slot=tabs-list]]:pointer-events-none [&_[data-slot=tabs-list]]:opacity-50"
      element :field, "relative"
      element :input, "w-full"
      element :clear, "absolute end-2.5 top-1/2 size-4 -translate-y-1/2 cursor-pointer rounded-xs opacity-70 " \
                      "ring-offset-background transition-opacity hover:opacity-100 focus:ring-2 focus:ring-ring " \
                      "focus:ring-offset-2 focus:outline-none [&_svg]:size-4"
      element :periods, "flex flex-wrap items-center justify-between gap-3"
      element :period_tabs, "[&_[data-slot=tabs-trigger]]:px-1 [&_[data-slot=tabs-trigger]]:py-1 " \
                            "[&_[data-slot=tabs-trigger]]:font-normal sm:[&_[data-slot=tabs-trigger]]:px-2.5"
      element :nav, "flex items-center"
      element :nav_button, "size-8.5"
      element :days, "w-full pb-1"
      element :months, "flex w-full flex-wrap items-start justify-between gap-5"
      # Poetry's Calendar, filling its half of the row, its own arrows
      # hidden and its caption as tall as a day, as the original's.
      element :calendar, "w-auto min-w-0 flex-1 p-0 [&_[data-slot=calendar-nav]]:h-(--cell-size) " \
                         "[&_[data-slot=calendar-nav]]:pb-0 [&_[data-slot=calendar-nav]>[data-slot=button]]:hidden"
      element :calendar_second, "max-md:hidden"
      element :view, "-mr-3 w-full"
      element :scroller, "h-[200px] w-full pe-3"
      element :years, "w-full space-y-6"
      element :year_label, "mb-3 text-sm font-medium text-muted-foreground"
      element :grid, "grid gap-2"
      element :columns_2, "grid-cols-2"
      element :columns_3, "grid-cols-3"
      element :columns_4, "grid-cols-4"
      element :cell, "data-in-range:bg-accent dark:data-in-range:bg-accent/60 data-selected:border-transparent " \
                     "data-selected:bg-primary data-selected:text-primary-foreground " \
                     "data-selected:hover:bg-primary/90 data-selected:hover:text-primary-foreground " \
                     "dark:data-selected:bg-primary dark:data-selected:hover:bg-primary/90"
    end
  end
end
