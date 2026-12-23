# community_react_aria_tailwind_daterangepicker - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_react_aria_tailwind_daterangepicker (`react_aria_tailwind_daterangepicker`)

Class: Community::ReactAriaTailwindDaterangepicker::Component - BEM block `community-react_aria_tailwind_daterangepicker`.
- `description:` (string) - Help text under the field (hidden while an error shows).
- `disabled:` (boolean) - default false - Disables both fields and the calendar button.
- `error_message:` (string) - An error under the field; marks both dates invalid.
- `label:` (string) - The visible field label; it names the group of two date fields.
- `max:` (any) - The latest allowed date (Date or ISO string).
- `min:` (any) - The earliest allowed date (Date or ISO string).
- `name:` (string) - required - The form base: the dates post as name[start] and name[end].
- `open:` (boolean) - default false - Server-renders the calendar popover open.
- `value:` (any) - The preselected range: Date..Date, [start, end] or { start:, end: }.
- PART `react-aria-tailwind-daterangepicker` - The root: wires the fields to the calendar
- PART `react-aria-tailwind-daterangepicker-group` - The field: the two dates, the dash and the calendar button | states: data-invalid (error_message: is set); data-disabled (disabled: is set)
- PART `react-aria-tailwind-daterangepicker-fields` - The scrolling row holding the start date, the dash and the end date
- PART `react-aria-tailwind-daterangepicker-dash` - The dash between the two dates
- WIRING root: `community--react-aria-css-daterangepicker` registers; actions picked on poetry:calendar:change, typed on poetry:date-field:change
- RULE: name: is the form base: the dates post as name[start] and name[end], ISO yyyy-mm-dd.
- RULE: value: preselects the range - Date..Date, [start, end] or { start:, end: }.
- RULE: Always pass label: (the visible field label); it names the group of two fields.
- RULE: Listen for community--react-aria-css-daterangepicker:change (detail.start, detail.end).
