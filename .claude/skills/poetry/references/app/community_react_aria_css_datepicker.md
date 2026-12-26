# community_react_aria_css_datepicker - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_react_aria_css_datepicker (`react_aria_css_datepicker`)

Class: Community::ReactAriaCssDatepicker::Component - BEM block `community-react_aria_css_datepicker`.
- `description:` (string) - Help text under the field, hidden while it is invalid.
- `disabled:` (boolean) - default false - Disables the field and its button.
- `error_message:` (string) - The error line; its presence marks the field invalid.
- `granularity:` (symbol) - one of day|minute|second, default "day" - The smallest unit the field edits: :day, or :minute or :second to add time segments (Poetry's DateTimeField); the calendar still picks the day.
- `input_id:` (string) - The native input's DOM id; derived from name: when absent.
- `invalid:` (boolean) - default false - Marks the field invalid without an error line.
- `label:` (string) - The visible label above the field.
- `max:` (any) - The latest selectable date (Date or ISO string).
- `min:` (any) - The earliest selectable date (Date or ISO string).
- `month:` (any) - The month the calendar opens on when no value is set.
- `name:` (string) - required - The form field name; the date posts as ISO yyyy-mm-dd.
- `required:` (boolean) - default false - Marks the date required.
- `unavailable:` (any) - The days the calendar refuses, as Poetry's Calendar takes them: a list of days (a Date or ISO string), Ranges of days and weekday names (:saturday). They keep focus and the arrow keys, are struck through and cannot be picked; a typed date is not checked against the list.
- `value:` (any) - The chosen date, a Date or ISO string (a Time or ISO date-time with a time granularity); nil renders empty.
- PART `react-aria-css-datepicker` - The root: the label, the field row, the description and the error
- WIRING root: `community--react-aria-css-datepicker` registers; actions typed on poetry:date-field:change, picked on poetry:calendar:change
- RULE: name: is required; the date posts as ISO yyyy-mm-dd through the date field's native input.
- RULE: granularity: :minute (or :second) adds time segments; the value then posts as yyyy-mm-ddThh:mm(:ss).
- RULE: error_message: shows the error line and marks the field invalid; invalid: marks it without a line.
- RULE: unavailable: lists the days the calendar refuses (days, Ranges of days, weekday names); a typed date is not checked against it, so the model validates.
