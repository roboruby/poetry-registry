# frozen_string_literal: true

module Community
  module ManifestDateTimePicker
    # Style dictionary for the date and time picker: a card with the
    # calendar on the left and the time slots sliding in on the right
    # (stacked views on a phone), keyed on the root's data-view and
    # data-has-date.
    class Style < Poetry::Core::Style
      base "group/picker w-full min-w-0 rounded-xl bg-card p-6 text-card-foreground"

      element :title, "mb-6 text-xl font-semibold text-foreground"
      element :layout, "flex justify-center"
      element :calendar, "w-full max-w-76 shrink-0 group-data-[view=time]/picker:hidden md:group-data-[view=time]/picker:block"
      element :month_nav, "mb-4 flex items-center justify-center gap-4"
      element :nav_icon, "size-5 text-muted-foreground"
      element :month_label, "min-w-35 text-center text-base font-medium text-foreground"
      element :weekdays, "mb-2 grid grid-cols-7"
      element :weekday, "py-2 text-center text-xs font-medium text-muted-foreground"
      element :grid, "grid grid-cols-7 gap-y-1"
      element :day, "relative mx-auto flex size-10 items-center justify-center rounded-full text-sm outline-none transition-all duration-200 motion-reduce:transition-none " \
                    "focus-visible:ring-2 focus-visible:ring-ring/50 " \
                    "data-[kind=outside]:text-muted-foreground/30 " \
                    "data-[kind=unavailable]:cursor-default data-[kind=unavailable]:text-muted-foreground " \
                    "data-[kind=available]:cursor-pointer data-[kind=available]:bg-primary/10 data-[kind=available]:font-medium data-[kind=available]:text-primary " \
                    "data-[kind=selected]:bg-primary data-[kind=selected]:font-medium data-[kind=selected]:text-primary-foreground"
      element :today_dot, "absolute bottom-1 left-1/2 size-1 -translate-x-1/2 rounded-full bg-foreground"
      element :timezone, "mt-6"
      element :timezone_heading, "mb-2 text-sm font-medium text-foreground"
      element :zone_trigger, "group/zone flex items-center gap-2 text-left text-sm text-muted-foreground outline-none transition-colors hover:text-foreground focus-visible:text-foreground"
      element :zone_chevron, "size-3 shrink-0 transition-transform group-aria-expanded/zone:rotate-90"
      element :zone_panel, "w-80 max-w-[calc(100vw-2rem)] bg-popover p-0"
      element :zone_command, "[&_[data-slot=command-list]]:max-h-70"
      element :zone_item, "justify-between data-current:bg-muted"
      element :slots, "hidden w-full overflow-hidden transition-all duration-300 ease-out motion-reduce:transition-none group-data-[view=time]/picker:block " \
                      "md:block md:group-data-[has-date=false]/picker:w-0 md:group-data-[has-date=false]/picker:opacity-0 " \
                      "md:group-data-[has-date=true]/picker:ml-8 md:group-data-[has-date=true]/picker:w-50"
      element :slots_inner, "w-full md:w-50"
      element :back, "mb-4 flex items-center gap-2 text-sm text-muted-foreground hover:text-foreground md:hidden"
      element :date_header, "mb-4 whitespace-nowrap text-base font-medium text-foreground"
      element :slot_list, "max-h-80 space-y-2 overflow-y-auto"
      element :slot_row, "grid grid-cols-2 gap-2"
      element :slot, "col-span-2 h-13 rounded-lg border border-primary text-sm font-semibold text-primary outline-none transition-all duration-200 " \
                     "hover:bg-primary/5 focus-visible:ring-2 focus-visible:ring-ring/50 " \
                     "aria-pressed:col-span-1 aria-pressed:border-muted-foreground aria-pressed:bg-muted-foreground aria-pressed:text-background"
      element :proceed, "h-13 motion-safe:animate-[community-manifest-date-time-picker-in_200ms_ease-out_both]"
    end
  end
end
