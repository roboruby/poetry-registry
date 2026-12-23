# community_astryx_component_date_range_input - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_date_range_input (`astryx_component_date_range_input`)

Class: Community::AstryxComponentDateRangeInput::Component - BEM block `community-astryx_component_date_range_input`.
- `calendar_label:` (string) - The calendar dialog's accessible name ("Choose date range").
- `clear:` (boolean) - default true - Shows a clear button at the box's end while a range is set.
- `described_by:` (string) - More ids that describe the trigger, after the field's own.
- `description:` (string) - Help text under the label, above the field.
- `disabled:` (boolean) - default false - Dims the field, which keeps its tab stop (aria-disabled) and opens nothing.
- `disabled_message:` (string) - With disabled:, why: a tooltip above the field and the trigger's description.
- `id:` (string) - required - The trigger's DOM id: the label's for, and the start of every other id the field renders.
- `label:` (string) - The field's label, always rendered for assistive technology (required without labelled_by:).
- `label_hidden:` (boolean) - default false - Keeps the label and the description for assistive technology only.
- `label_tooltip:` (string) - Help shown by an info tip after the label.
- `labelled_by:` (string) - The id of an element that names the trigger: renders the control alone, with no field.
- `loading:` (boolean) - default false - Dims the field, shows a spinner, sets aria-busy and opens nothing.
- `max:` (any) - The latest date that can be picked.
- `max_range_span:` (integer) - The most days a range may span, both ends counted: days farther from a marked start are disabled.
- `min:` (any) - The earliest date that can be picked.
- `min_range_span:` (integer) - The fewest days a range may span, both ends counted: days nearer a marked start are disabled.
- `name:` (string) - The form param the range posts under, as name[start] and name[end] (ISO dates).
- `number_of_months:` (integer) - one of 1|2, default 2 - The months the calendar shows side by side: 1 or 2.
- `optional:` (boolean) - default false - Shows the Optional mark; it wins over required:.
- `placeholder:` (string) - What the trigger shows without a range ("Select date range").
- `presets:` (any) - Quick ranges beside the calendar: [{ label:, start:, end: }], the dates ISO strings or Dates.
- `required:` (boolean) - default false - Shows the Required mark and describes the trigger as required.
- `size:` (symbol) - one of sm|md|lg, default "md" - The field's height: sm 28px, md 32px, lg 36px.
- `status:` (symbol) - one of error|warning|success - error, warning or success: the field's edge and the status message's tint.
- `status_message:` (string) - The status's message.
- `status_variant:` (symbol) - one of attached|detached|tooltip, default "attached" - attached tucks the message under the field with a glyph inside it; detached floats it below; tooltip shows only the glyph, a button that shows the message.
- `today:` (any) - The day the calendar rings as today, opens on without a range and reads the year against (Date.current by default).
- `value:` (any) - The range: { start:, end: } of ISO strings or Dates, [start, end], or a Date range. Unset, none.
- `week_start:` (integer) - default 0 - The calendar's first weekday column, 0 for Sunday to 6 for Saturday.
- PART `astryx-component-date-range-input` - The control: the box, its calendar, the hidden fields and the live region | states: data-size=sm|md|lg (always - the field's height); data-status=error|warning|success (set when status: is); data-disabled (set when disabled: is); data-loading (set when loading: is); data-has-value (a range is set (the controller flips it))
- PART `astryx-component-date-range-input-box` - The bordered box: the calendar button, the trigger and the end controls
- PART `astryx-component-date-range-input-toggle` - The calendar button at the box's start, out of the tab order, named Open calendar or Close calendar
- PART `popover-trigger` - The trigger: a button showing the range or the placeholder, named "<label>: <range>"; Poetry's popover finds it by this slot
- PART `astryx-component-date-range-input-trigger` - The trigger of a disabled or busy field, which opens nothing
- PART `astryx-component-date-range-input-spinner` - With loading: the spinner
- PART `astryx-component-date-range-input-clear` - The clear button's wrapper, shown while a range is set
- PART `astryx-component-date-range-input-status` - The status glyph (a button with the tooltip variant)
- PART `astryx-component-date-range-input-start-value` - The hidden field posting the start under name[start]
- PART `astryx-component-date-range-input-end-value` - The hidden field posting the end under name[end]
- PART `astryx-component-date-range-input-announcer` - The polite live region that says each pick
- PART `astryx-component-date-range-input-panel` - The dialog: Poetry's popover content wearing the popover, button and calendar restyles
- PART `astryx-component-date-range-input-scroller` - Scrolls the panel when it is taller than the window
- PART `astryx-component-date-range-input-layout` - The presets and the calendar side by side, stacked when they do not fit
- PART `astryx-component-date-range-input-presets` - The group of preset buttons, named Preset date ranges
- PART `astryx-component-date-range-input-preset` - One preset; aria-current while it is the range, aria-disabled when it breaks a bound
- PART `astryx-component-date-range-input-pane` - The calendar: the header over the months
- PART `astryx-component-date-range-input-header` - The previous and next month buttons round the months' names
- PART `astryx-component-date-range-input-caption` - The months shown ("March 2026 – April 2026")
- PART `astryx-component-date-range-input-months` - The months side by side, each a poetry_calendar in range mode
- WIRING root: `community--astryx-component-date-range-input` (unless inert?) registers; values value, min, max, min_span, max_span, today, months, week_start, month_names, short_month_names, messages; actions opened on poetry:popover:open, closed on poetry:popover:closed, morphed on turbo:morph-element
- WIRING box: `poetry--core--popper` targets anchor | `community--astryx-component-date-range-input` (unless inert?) targets box
- WIRING toggle: `community--astryx-component-date-range-input` (unless inert?) actions toggle on click; targets toggle
- WIRING trigger: `community--astryx-component-date-range-input` (unless inert?) targets trigger
- WIRING clear: `community--astryx-component-date-range-input` (unless inert?) actions clear on click; targets clear
- WIRING start_value: `community--astryx-component-date-range-input` (unless inert?) targets start
- WIRING end_value: `community--astryx-component-date-range-input` (unless inert?) targets end
- WIRING announcer: `community--astryx-component-date-range-input` (unless inert?) targets announcer
- RULE: value: is { start:, end: } (ISO dates or Date objects), [start, end] or a Date range; name: posts name[start] and name[end].
- RULE: presets: is [{ label:, start:, end: }] with dates the host computes (Date.current - 6 .. Date.current for the last 7 days).
- RULE: Listen for community--astryx-component-date-range-input:change (detail { value }, { start, end } or null) to act on a range.
- RULE: Inside another control, render it alone with labelled_by: the id of the element that names it; described_by: adds the ids that describe it.
