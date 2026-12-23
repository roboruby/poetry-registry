# community_manifest_date_time_picker - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_date_time_picker (`manifest_date_time_picker`)

Class: Community::ManifestDateTimePicker::Component - BEM block `community-manifest_date_time_picker`.
- `available_dates:` (any) - default [] - The days that can be picked: Dates or ISO date strings.
- `available_time_slots:` (any) - default [] - The time slots offered for a picked day, such as "11:30am".
- `month:` (any) - The month shown first (any day in it); the selected date's month, or this month.
- `now:` (any) - The moment the picker treats as now (a Time or ISO 8601 string): today's dot and the zones' clock times; the clock otherwise.
- `selected_date:` (any) - The day picked on first render: a Date or ISO date string.
- `selected_time:` (string) - The slot picked on first render; needs selected_date.
- `show_timezone:` (boolean) - default true - Shows the time zone picker under the calendar.
- `show_title:` (boolean) - default true - Shows the title.
- `timezone:` (string) - The time zone shown first, by its name ("Pacific Time - US & Canada"); Eastern Time otherwise.
- `title:` (string) - The heading over the picker.
- `week_starts_on:` (symbol) - one of sunday|monday|saturday, default "sunday" - The first day of the week: sunday, monday or saturday.
- PART `manifest-date-time-picker` - The card holding the title, the calendar and the time slots
- PART `manifest-date-time-picker-calendar` - The month navigation, the day grid and the time zone picker
- PART `manifest-date-time-picker-day` - One day of the grid | states: data-kind=outside|unavailable|available|selected
- PART `manifest-date-time-picker-timezone` - The time zone label and its searchable popover
- PART `manifest-date-time-picker-slots` - The time slot column, revealed once a date is picked
- PART `manifest-date-time-picker-slot` - One time slot, aria-pressed when picked
- WIRING root: `community--manifest-date-time-picker` registers; values month, available, selected, time, offset, zone, now (if fixed_now?); actions pickZone on poetry:command:select
- WIRING prev: `community--manifest-date-time-picker` actions prevMonth on click
- WIRING next_month: `community--manifest-date-time-picker` actions nextMonth on click
- WIRING month_label: `community--manifest-date-time-picker` targets monthLabel
- WIRING day: `community--manifest-date-time-picker` actions pickDate on click; targets day
- WIRING zone_label: `community--manifest-date-time-picker` targets zoneLabel
- WIRING back: `community--manifest-date-time-picker` actions back on click
- WIRING date_header: `community--manifest-date-time-picker` targets dateHeader
- WIRING slot: `community--manifest-date-time-picker` actions pickTime on click; targets slot
- WIRING proceed: `community--manifest-date-time-picker` actions proceed on click; targets proceed
- RULE: available_dates: is a list of Dates (or ISO date strings); only those days can be picked.
- RULE: available_time_slots: is a list of strings such as "11:30am", offered for every available date.
- RULE: now: (a Time or ISO 8601 string) fixes today and the zones' clock times; without it they follow the clock.
- RULE: Next only dispatches community--manifest-date-time-picker:next with { date, time, timezone }; the host page books the slot.
