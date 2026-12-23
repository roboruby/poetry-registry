# community_react_aria_tailwind_datepicker - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_react_aria_tailwind_datepicker (`react_aria_tailwind_datepicker`)

Class: Community::ReactAriaTailwindDatepicker::Component - BEM block `community-react_aria_tailwind_datepicker`.
- `description:` (string) - Help text under the field, hidden while it is invalid.
- `disabled:` (boolean) - default false - Disables the field and its calendar button.
- `error_message:` (string) - The error line; its presence marks the field invalid.
- `input_id:` (string) - The native input's DOM id; derived from name: when absent.
- `label:` (string) - The visible label above the field.
- `max:` (any) - The latest selectable date (Date or ISO string).
- `min:` (any) - The earliest selectable date (Date or ISO string).
- `month:` (any) - The month the calendar opens on when no value is set.
- `name:` (string) - required - The form field name; the date posts as ISO yyyy-mm-dd.
- `required:` (boolean) - default false - Marks the date required.
- `value:` (any) - The chosen date, a Date or ISO string; nil renders empty.
- PART `react-aria-tailwind-datepicker` - The root: the label, the field row, the description and the error | states: data-disabled (the picker is disabled)
- WIRING root: `community--react-aria-css-datepicker` registers; actions typed on poetry:date-field:change, picked on poetry:calendar:change
- RULE: name: is required; the date posts as ISO yyyy-mm-dd through the date field's native input.
- RULE: error_message: shows the error line and marks the field invalid; disabled: disables the field and its button.
