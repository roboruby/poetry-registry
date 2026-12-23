# community_reui_date_selector - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_reui_date_selector (`reui_date_selector`)

Class: Community::ReuiDateSelector::Component - BEM block `community-reui_date_selector`.
- `allow_range:` (boolean) - default true - Offers "between": ranges of days, months, quarters and years.
- `apply:` (boolean) - default false - Picks are a draft until a button's --apply command commits them.
- `base_year:` (integer) - The year that list centres on (today's by default).
- `day_format:` (string) - default "%m/%d/%Y" - How a day is written: %d, %-d, %m, %-m and %Y.
- `day_formats:` (any) - The formats a typed day is read in, after day_format:.
- `default_operator:` (symbol) - one of is|before|after|between, default "is" - The operator chosen when value: names none.
- `default_period:` (symbol) - default "day" - The period shown when value: names none.
- `i18n:` (any) - default {} - Labels and names over the defaults (see DEFAULT_I18N).
- `input_hint:` (string) - Makes the field typeable, and is its placeholder while it has focus.
- `label:` (string) - The heading beside the operator tabs ("Due date"); it names the selector.
- `max_year:` (integer) - default 2026 - The last year the grids list.
- `min_year:` (integer) - default 2015 - The first year the grids list.
- `name:` (string) - The form parameter the hidden inputs submit the value under.
- `period_types:` (any) - The period tabs offered, of :day, :month, :quarter, :half_year and :year (all by default).
- `preset_mode:` (symbol) - one of is|before|after|between - Fixes the operator (:is, :before, :after or :between); its tabs are disabled.
- `show_input:` (boolean) - default true - Shows the text field above the periods.
- `show_two_months:` (boolean) - default true - Shows two months side by side from the md breakpoint up.
- `today:` (any) - Today, a Date or ISO text (Date.current by default).
- `value:` (any) - The value: a hash of period:, operator:, the dates and the indices.
- `week_start:` (integer) - default 0 - The calendars' first weekday, 0 for Sunday to 6 for Saturday.
- `year_range:` (integer) - default 10 - How many years the grids list when min_year: or max_year: is nil.
- PART `reui-date-selector` - The root: a group named by the label, the controller's element
- PART `reui-date-selector-header` - The row of the label and the operator tabs
- PART `reui-date-selector-label` - The heading that names the selector (label:)
- PART `reui-date-selector-field` - The text field and its clear button
- PART `reui-date-selector-clear` - The button that empties the selection, shown while the field has text
- PART `reui-date-selector-periods` - The row of the period tabs and the month arrows
- PART `reui-date-selector-nav` - The Today, previous and next month buttons, in the day view
- PART `reui-date-selector-days` - The day view: the calendars side by side | states: data-range (set while picks make a range ("between"))
- PART `reui-date-selector-months` - The row the calendars share
- PART `reui-date-selector-view` - A period's grid in its scroll area | states: data-period=month|quarter|half-year|year (always)
- PART `reui-date-selector-years` - The years of a month, quarter or half-year grid
- PART `reui-date-selector-year` - One year's heading and its grid
- PART `reui-date-selector-year-label` - The year's heading, which names its grid
- PART `reui-date-selector-grid` - One year's buttons, or the list of years
- PART `reui-date-selector-value` - A hidden input of the value, with name:
- WIRING root: `community--reui-date-selector` registers; values value, today, allow_range, preset_mode (if preset_mode), apply, input_hint (if input_hint), placeholder, day_format, day_formats, labels; actions command on command, clicked on click, hovered on mouseover, left on mouseleave, keyed on keydown, typed on input, focused on focusin, blurred on focusout, tabbed on poetry:tabs:change, morphed on turbo:morph-element
- WIRING operator_tabs: `community--reui-date-selector` targets operators
- WIRING period_tabs: `community--reui-date-selector` targets periods
- WIRING text_input: `community--reui-date-selector` targets input
- WIRING clear: `community--reui-date-selector` targets clear
- WIRING nav: `community--reui-date-selector` targets nav
- WIRING today: `community--reui-date-selector` targets today
- WIRING previous: `community--reui-date-selector` targets previous
- WIRING next: `community--reui-date-selector` targets next
- WIRING days: `community--reui-date-selector` targets days
- WIRING calendar: `community--reui-date-selector` targets calendar
- WIRING view: `community--reui-date-selector` targets view
- WIRING hidden_input: `community--reui-date-selector` targets field
- RULE: value: is a plain hash { period:, operator:, start_date:, end_date:, year:, month:, quarter:, half_year:, range_start: { year:, value: }, range_end: { year:, value: } }; month, quarter and half_year count from 0.
- RULE: Listen for community--reui-date-selector:change (detail { value }); give it name: to post the value from hidden inputs (name[period], name[start_date], name[range_start][year]).
- RULE: In a popover or dialog with Cancel and Apply, pass apply: true and an id:, and give the buttons command: "--cancel" or "--apply" with commandfor: that id; an element with data-reui-date-selector-for: that id shows the applied value.
- RULE: Pass today: in tests and demos: the day view and the Today button read it.
- RULE: Translate with i18n: { filter_types:, period_types:, months:, months_short:, quarters:, half_years:, weekdays:, weekdays_short:, placeholder: } or the community.reui_date_selector.* keys.
