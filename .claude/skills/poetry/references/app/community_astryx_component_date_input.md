# community_astryx_component_date_input - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_date_input (`astryx_component_date_input`)

Class: Community::AstryxComponentDateInput::Component - BEM block `community-astryx_component_date_input`.
- `calendar_label:` (string) - The calendar dialog's accessible name ("Choose date").
- `clear:` (boolean) - default false - Shows a clear button at the box's end while a date is set.
- `date_format:` (symbol) - one of date|date_long|date_weekday|system_date, default "date_long" - How the field writes the date: date_long (March 21, 2026), date (Mar 21, 2026), date_weekday (Sat, Mar 21, 2026) or system_date (2026-03-21).
- `described_by:` (string) - More ids that describe the input, after the field's own.
- `description:` (string) - Help text under the label, above the field.
- `disabled:` (boolean) - default false - Dims the field, which keeps its tab stops (aria-disabled, read only) and opens nothing.
- `disabled_message:` (string) - With disabled:, why: a tooltip above the field and the input's description.
- `entry_error_behavior:` (symbol) - one of complete|blur_or_enter - complete shows a real-date or range error as soon as the typed date is whole; blur_or_enter waits for Enter or blur. Unset, the form layout's default, else complete.
- `id:` (string) - required - The input's DOM id: the label's for, and the start of every other id the field renders.
- `label:` (string) - The field's label, always rendered for assistive technology (required without labelled_by:).
- `label_hidden:` (boolean) - default false - Keeps the label and the description for assistive technology only.
- `label_tooltip:` (string) - Help shown by an info tip after the label.
- `labelled_by:` (string) - The id of an element that names the input: renders the control alone, with no field.
- `live_status:` (boolean) - default false - The status can change in the browser: a host's script writes the field's status and message values (astryx-component-field's live_status:). With labelled_by:, the field that composes the box is live, and the box joins its seam.
- `loading:` (boolean) - default false - Shows a spinner, sets aria-busy, and holds typing and picking.
- `max:` (any) - The latest date that can be typed or picked.
- `min:` (any) - The earliest date that can be typed or picked.
- `name:` (string) - The form param the ISO date posts under, from a hidden field.
- `optional:` (boolean) - default false - Shows the Optional mark; it wins over required:.
- `placeholder:` (string) - What the empty field shows ("Select a date").
- `required:` (boolean) - default false - Shows the Required mark and sets aria-required on the input.
- `size:` (symbol) - one of sm|md|lg, default "md" - The field's height: sm 28px, md 32px, lg 36px.
- `status:` (symbol) - one of error|warning|success - error, warning or success: the field's edge and the status message's tint.
- `status_message:` (string) - The status's message.
- `status_variant:` (symbol) - one of attached|detached|tooltip, default "attached" - attached tucks the message under the field with a glyph inside it; detached floats it below; tooltip shows only the glyph, a button that shows the message.
- `today:` (any) - The day the calendar rings as today and opens on without a value (Date.current by default).
- `value:` (any) - The date: an ISO string (yyyy-mm-dd) or a Date.
- `week_start:` (integer) - default 0 - The calendar's first weekday column, 0 for Sunday to 6 for Saturday.
- PART `astryx-component-date-input` - The control: the box, its calendar, the hidden value and the live region | states: data-size=sm|md|lg (always - the field's height); data-status=error|warning|success (set when status: is); data-disabled (set when disabled: is); data-loading (set when loading: is); data-has-value (a date is set (the controller flips it)); data-rejected (the typed text is not a date the field takes (the controller sets it)); data-own-error (the rejection shows its own message and glyph, no host's error with a message winning over it (the controller sets it))
- PART `astryx-component-date-input-box` - The bordered box: the calendar button, the input and the end controls
- PART `popover-trigger` - The calendar button at the box's start, named Open calendar or Close calendar: Poetry's popover finds it by this slot
- PART `astryx-component-date-input-toggle` - The calendar button of a disabled or busy field, which opens nothing
- PART `astryx-component-date-input-input` - The text input, role=combobox, aria-haspopup=dialog
- PART `astryx-component-date-input-spinner` - With loading: the spinner
- PART `astryx-component-date-input-clear` - The clear button's wrapper, shown while a date is set
- PART `astryx-component-date-input-status` - The status glyph (a button with the tooltip variant)
- PART `astryx-component-date-input-entry-glyph` - The error glyph a rejected entry shows in the status glyph's place
- PART `astryx-component-date-input-value` - The hidden field posting the ISO date under name:
- PART `astryx-component-date-input-alert` - The assertive live region that says a rejection
- PART `astryx-component-date-input-entry-error` - The status a rejected entry shows in place of the field's own
- PART `astryx-component-date-input-panel` - The calendar's panel: Poetry's popover content wearing the popover, button and calendar restyles
- PART `astryx-component-date-input-glyph-template` - With live_status: the status glyph of one status, which the field's controller stamps in the glyph's place | states: data-status=error|warning|success (always - the status it holds); data-plain (the tooltip variant's glyph for a status with no message)
- WIRING root: `community--astryx-component-date-input` (unless inert?) registers; values value, date_format, min, max, month, entry_error_behavior, messages, live; actions opened on poetry:popover:open, closed on poetry:popover:closed, morphed on turbo:morph-element | `community--astryx-component-field` targets edge (if live_status)
- WIRING status: `community--astryx-component-field` targets glyph (if live_status)
- WIRING glyph_template: `community--astryx-component-field` targets glyphTemplate
- WIRING box: `poetry--core--popper` targets anchor | `community--astryx-component-date-input` (unless inert?) actions leave on focusout; targets box
- WIRING toggle: `community--astryx-component-date-input` (unless inert?) targets toggle
- WIRING input: `community--astryx-component-date-input` (unless inert?) actions typed on input, keydown on keydown, press on click, blurred on blur; targets input
- WIRING clear: `community--astryx-component-date-input` (unless inert?) actions clear on click; targets clear
- WIRING value: `community--astryx-component-date-input` (unless inert?) targets value
- WIRING alert: `community--astryx-component-date-input` (unless inert?) targets alert
- RULE: value:, min: and max: are ISO dates (yyyy-mm-dd) or Date objects; name: posts the ISO date from a hidden field.
- RULE: Listen for community--astryx-component-date-input:change (detail { value }, an ISO date or null) to act on a date.
- RULE: date_format: is :date_long (the default), :date, :date_weekday or :system_date; never pass format:.
- RULE: Inside another control, render it alone with labelled_by: the id of the element that names it; described_by: adds the ids that describe it, and community--astryx-component-date-input:entry-error (detail { error }) carries a rejection.
