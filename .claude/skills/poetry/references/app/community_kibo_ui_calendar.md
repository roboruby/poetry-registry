# community_kibo_ui_calendar - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_kibo_ui_calendar (`kibo_ui_calendar`)

Class: Community::KiboUiCalendar::Component - BEM block `community-kibo_ui_calendar`.
- `date_picker:` (boolean) - default true - Renders the month and year pickers.
- `end_year:` (integer) - The year picker's last year; the latest of the year shown and the features' end years when blank.
- `features:` (any) - default [] - The features: { id:, name:, start_at:, end_at:, status: { name:, color: } } hashes.
- `locale:` (string) - The locale of the month and weekday names (I18n's date.month_names and date.abbr_day_names); I18n.locale when blank or not available.
- `month:` (integer) - The month shown, 1 (January) to 12; the current month when blank.
- `pagination:` (boolean) - default true - Renders the previous and next month arrows.
- `start_day:` (integer) - default 0 - The first day of each week: 0 is Sunday, 1 Monday.
- `start_year:` (integer) - The year picker's first year; the earliest of the year shown and the features' years when blank.
- `year:` (integer) - The year shown; the current year when blank.
- PART `kibo-ui-calendar` - The root column: the date row over the grid
- PART `kibo-ui-calendar-date` - The row holding the pickers and the arrows
- PART `kibo-ui-calendar-pickers` - The month and year pickers, each Poetry's Combobox
- PART `kibo-ui-calendar-pagination` - The previous and next month arrows, each Poetry's Button
- PART `kibo-ui-calendar-previous` - The previous month arrow
- PART `kibo-ui-calendar-next` - The next month arrow
- PART `kibo-ui-calendar-grid` - The table of the month: the weekday row over the weeks, named by the month
- PART `kibo-ui-calendar-header` - The weekday row
- PART `kibo-ui-calendar-body` - The weeks; the controller redraws them when the month changes
- PART `kibo-ui-calendar-week` - One week, seven cells
- PART `kibo-ui-calendar-day` - One day's cell | states: data-outside (the day belongs to the month before or after: the secondary fill)
- PART `kibo-ui-calendar-day-number` - The day of the month
- PART `kibo-ui-calendar-features` - The features that end on the day, up to three
- PART `kibo-ui-calendar-item` - One feature: its status dot and its name
- PART `kibo-ui-calendar-item-status` - The dot in the feature's status colour, named by the status
- PART `kibo-ui-calendar-item-name` - The feature's name, cut short where it does not fit
- PART `kibo-ui-calendar-more` - "+N more" under a day with more than three features
- WIRING root: `community--kibo-ui-calendar` registers; values month, year, start_day, features, month_names, words; actions pick on poetry:combobox:change, morphed on turbo:morph-element
- WIRING month_picker: `community--kibo-ui-calendar` targets monthPicker
- WIRING year_picker: `community--kibo-ui-calendar` targets yearPicker
- WIRING previous: `community--kibo-ui-calendar` actions previous on click
- WIRING next: `community--kibo-ui-calendar` actions next on click
- WIRING grid: `community--kibo-ui-calendar` targets grid
- WIRING body: `community--kibo-ui-calendar` targets body
- WIRING prototypes: `community--kibo-ui-calendar` targets prototypes
- RULE: features: is an array of { id:, name:, start_at:, end_at:, status: { name:, color: } } hashes; each shows on the day it ends (end_at:), at most three a day, then "+N more".
- RULE: month: runs 1 to 12. The arrows and pickers move the month in the browser and dispatch community--kibo-ui-calendar:change with { month, year }; nothing posts.
- RULE: A status colour is the host's data (#6B7280, oklch(...)): it paints the dot as an inline background colour.
