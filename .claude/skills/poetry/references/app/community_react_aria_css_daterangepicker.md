# community_react_aria_css_daterangepicker - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_react_aria_css_daterangepicker (`react_aria_css_daterangepicker`)

Class: Community::ReactAriaCssDaterangepicker::Component - BEM block `community-react_aria_css_daterangepicker`.
- `contiguous:` (boolean) - default true - Whether a range must be free of unavailable days: a pick that would run across one starts a new range at the picked day. false lets a range run across them (the original's allowsNonContiguousRanges).
- `description:` (string) - Help text under the field (hidden while an error shows).
- `disabled:` (boolean) - default false - Disables both fields and the button.
- `error_message:` (string) - An error under the field; marks both dates invalid.
- `granularity:` (symbol) - one of day|minute|second, default "day" - The smallest unit each end edits: :day, or :minute or :second to add time segments (Poetry's DateTimeField); the calendar still picks the days.
- `label:` (string) - The visible field label; it names the group of two date fields.
- `max:` (any) - The latest allowed date (Date or ISO string).
- `min:` (any) - The earliest allowed date (Date or ISO string).
- `name:` (string) - required - The form base: the dates post as name[start] and name[end].
- `open:` (boolean) - default false - Server-renders the calendar popover open.
- `unavailable:` (any) - The days the calendar refuses, as Poetry's Calendar takes them: a list of days (a Date or ISO string), Ranges of days and weekday names (:saturday). They keep focus and the arrow keys, are struck through and cannot be picked; typed dates are not checked against the list.
- `value:` (any) - The preselected range: Date..Date, [start, end] or { start:, end: } (Times or ISO date-times with a time granularity).
- PART `react-aria-css-daterangepicker` - The root: the glue controller between the fields and the calendar
- PART `react-aria-css-daterangepicker-group` - The inset field: the two dates, the dash and the chevron button | states: data-invalid (error_message: is set); data-disabled (disabled: is set)
- PART `react-aria-css-daterangepicker-fields` - The row holding the start date, the dash and the end date
- WIRING root: `community--react-aria-css-daterangepicker` registers; actions picked on poetry:calendar:change, typed on poetry:date-field:change
- RULE: name: is the form base: the dates post as name[start] and name[end], ISO yyyy-mm-dd.
- RULE: value: preselects the range - Date..Date, [start, end] or { start:, end: }.
- RULE: Always pass label: (the visible field label); it names the group of two fields.
- RULE: Listen for community--react-aria-css-daterangepicker:change (detail.start, detail.end).
- RULE: granularity: :minute (or :second) adds time segments at both ends; each posts as yyyy-mm-ddThh:mm(:ss).
- RULE: unavailable: lists the days the calendar refuses (days, Ranges of days, weekday names); a pick that would run across one starts a new range there unless contiguous: false. Typed dates are not checked: the model validates.
