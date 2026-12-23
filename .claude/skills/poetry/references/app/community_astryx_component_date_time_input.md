# community_astryx_component_date_time_input - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_date_time_input (`astryx_component_date_time_input`)

Class: Community::AstryxComponentDateTimeInput::Component - BEM block `community-astryx_component_date_time_input`.
- `clear:` (boolean) - default false - Shows a clear button in the date box while a value is set.
- `date_format:` (symbol) - default "date_long" - How the date box writes the date: date_long (March 21, 2026), date (Mar 21, 2026), date_weekday (Sat, Mar 21, 2026) or system_date (2026-03-21).
- `description:` (string) - Help text under the label, above the row.
- `disabled:` (boolean) - default false - Dims both boxes, which keep their tab stops (aria-disabled, read only) and take nothing.
- `disabled_message:` (string) - With disabled:, why: a tooltip above the hovered or focused box, and both inputs' description.
- `entry_error_behavior:` (symbol) - one of complete|blur_or_enter - complete shows a refused date or time as soon as it is whole; blur_or_enter waits for Enter or blur. Unset, the form layout's default, else complete.
- `hour_format:` (symbol) - one of h12|h24 - h12 ("2:30 PM") or h24 ("14:30"); unset, the locale's clock.
- `id:` (string) - The date input's DOM id: the label's for, and the start of every other id the field renders.
- `label:` (string) - required - The field's label, which names the date input.
- `label_hidden:` (boolean) - default false - Keeps the label and the description for assistive technology only.
- `label_tooltip:` (string) - Help shown by an info tip after the label.
- `live_status:` (boolean) - default false - The status can change in the browser: a host's script writes the field's status and message values (astryx-component-field's live_status:), and both boxes follow.
- `loading:` (boolean) - default false - Shows a spinner in the date box, dims both boxes and holds typing and picking.
- `max:` (any) - The latest date-time: its date bounds the calendar and the typed date, its time the time on that day.
- `min:` (any) - The earliest date-time: its date bounds the calendar and the typed date, its time the time on that day.
- `name:` (string) - The form param the date-time posts under, from one hidden field; empty until both parts are set.
- `optional:` (boolean) - default false - Shows the Optional mark; it wins over required:.
- `placeholder:` (string) - What the empty date box shows ("Select a date").
- `required:` (boolean) - default false - Shows the Required mark and sets aria-required on both inputs.
- `seconds:` (boolean) - default false - Reads, writes and posts seconds in the time.
- `size:` (symbol) - one of sm|md|lg, default "md" - Both boxes' height: sm 28px, md 32px, lg 36px.
- `status:` (symbol) - one of error|warning|success - error, warning or success: both boxes' edge and the status message's tint.
- `status_message:` (string) - The status's message, under the row.
- `status_variant:` (symbol) - one of detached|attached|tooltip, default "detached" - detached (the original's) floats the message under the row; attached tucks it under the row with the glyph in the date box; tooltip shows only that glyph, a button.
- `time_increment:` (integer) - one of 1|5|10|15|30, default 1 - The minutes ArrowUp and ArrowDown step the time by: 1, 5, 10, 15 or 30.
- `time_label:` (string) - The time input's accessible name ("<label> time").
- `time_placeholder:` (string) - What the empty time box shows ("Select a time").
- `today:` (any) - The day the calendar rings as today and opens on without a value (Date.current by default).
- `value:` (any) - The date-time: an ISO string ("2026-03-21T14:30", or with seconds) or a Time, read as wall time.
- `week_start:` (integer) - default 0 - The calendar's first weekday column, 0 for Sunday to 6 for Saturday.
- PART `astryx-component-date-time-input` - The control: the row, the two names and the hidden value, inside the field | states: data-size=sm|md|lg (always - both boxes' height); data-status=error|warning|success (set when status: is); data-status-variant=detached|attached|tooltip (always - where the status shows); data-disabled (set when disabled: is); data-loading (set when loading: is); data-entry-error (a rejected date or time shows its message (the controller sets it))
- PART `astryx-component-date-time-input-row` - The wrapping row of the date box and the time box, 8px apart
- PART `astryx-component-date-time-input-name` - The hidden text that names the date input
- PART `astryx-component-date-time-input-time-name` - The hidden text that names the time input
- PART `astryx-component-date-time-input-value` - The hidden field posting the date-time under name:
- PART `astryx-component-date-time-input-entry-message` - With the tooltip variant, a rejection's message for assistive technology only
- WIRING root: `community--astryx-component-date-time-input` (if controlled?) registers; values min, max, seconds, caller_message, live; actions dated on community--astryx-component-date-input:change, rejected on community--astryx-component-date-input:entry-error, timed on community--astryx-component-time-input:change, refused on community--astryx-component-time-input:entry-error, left on focusout, morphed on turbo:morph-element | `community--astryx-component-field` targets edge (if live_status)
- WIRING value: `community--astryx-component-date-time-input` (if controlled?) targets value
- RULE: value:, min: and max: are ISO date-times ("2026-03-21T14:30") or Time objects; name: posts the local wall time from one hidden field, empty until both the date and the time are set.
- RULE: Listen for community--astryx-component-date-time-input:change (detail { value }, the date-time or null).
- RULE: hour_format: is :h12 or :h24; leave it unset so the time follows the locale's clock.
