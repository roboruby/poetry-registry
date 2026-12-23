# community_astryx_component_time_input - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_time_input (`astryx_component_time_input`)

Class: Community::AstryxComponentTimeInput::Component - BEM block `community-astryx_component_time_input`.
- `autofocus:` (boolean) - default false - Focuses the input when the page loads.
- `clear:` (boolean) - default false - Shows a clear button at the field's end while a time is set.
- `described_by:` (string) - More ids that describe the input, after the field's own.
- `description:` (string) - Help text under the label, above the field.
- `disabled:` (boolean) - default false - Dims the field, which keeps its tab stop and reads only; the time still posts.
- `disabled_message:` (string) - With disabled:, why: a tooltip above the field and the input's description.
- `entry_error_behavior:` (symbol) - one of complete|blur_or_enter - complete shows a refused time typed out in full at once; blur_or_enter waits for Enter or blur. Unset, the enclosing form layout's default, else complete.
- `hour_format:` (symbol) - one of h12|h24 - h12 ("2:30 PM") or h24 ("14:30"); unset, the locale's clock.
- `id:` (string) - The input's DOM id: the label's for, and the start of every other id the field renders.
- `increment:` (integer) - default 1 - The minutes ArrowUp and ArrowDown step by.
- `label:` (string) - required - The field's label, always rendered for assistive technology (with labelled_by:, only in the clear button's name).
- `label_hidden:` (boolean) - default false - Keeps the label and the description for assistive technology only.
- `label_tooltip:` (string) - Help shown by an info tip after the label.
- `labelled_by:` (string) - The id of the element that names the input: the box renders alone, with no label, description or status.
- `live_status:` (boolean) - default false - The status can change in the browser: a host's script writes the field's status and message values (astryx-component-field's live_status:). With labelled_by:, the field that composes the box is live, and the box joins its seam.
- `loading:` (boolean) - default false - Shows a spinner in the field and sets aria-busy.
- `max:` (string) - The latest time allowed, ISO; later times are refused.
- `min:` (string) - The earliest time allowed, ISO; earlier times are refused.
- `name:` (string) - The form param the ISO time posts under, from a hidden field; empty when no time is set.
- `optional:` (boolean) - default false - Shows the Optional mark; it wins over required:.
- `placeholder:` (string) - The input's placeholder while empty ("Select a time").
- `required:` (boolean) - default false - Shows the Required mark and sets aria-required on the input.
- `seconds:` (boolean) - default false - Reads, writes and posts seconds.
- `size:` (symbol) - one of sm|md|lg, default "md" - The field's height: sm 28px, md 32px, lg 36px.
- `status:` (symbol) - one of error|warning|success - error, warning or success: the field's edge and the status message's tint.
- `status_message:` (string) - The status's message.
- `status_variant:` (symbol) - one of attached|detached|tooltip, default "attached" - attached tucks the message under the field with a glyph inside it; detached floats it below; tooltip shows only the glyph, a button that shows the message.
- `value:` (string) - The time, ISO ("14:30" or "14:30:45"), written in the field's form.
- PART `astryx-component-time-input` - The control: the field box, the hidden value and the refusal's status, inside the field's column | states: data-size=sm|md|lg (always - the field's height); data-status=error|warning|success (set when status: is); data-disabled (set when disabled: is); data-loading (set when loading: is); data-has-value (a time is set (the controller flips it)); data-rejected (the typed text is refused (the controller sets it)); data-own-error (the refusal shows its own Invalid time status (the controller sets it))
- PART `astryx-component-time-input-box` - The bordered field: the clock, the input, the spinner, the clear button and the status glyph
- PART `astryx-component-time-input-icon` - The leading clock glyph
- PART `astryx-component-time-input-input` - The text input
- PART `astryx-component-time-input-spinner` - While loading, the spinner
- PART `astryx-component-time-input-clear` - The clear button, shown while a time is set
- PART `astryx-component-time-input-status` - The host's status glyph (a button with the tooltip variant)
- PART `astryx-component-time-input-invalid-glyph` - The refusal's error glyph, shown in place of the host's
- PART `astryx-component-time-input-value` - The hidden field posting the ISO time under name:
- PART `astryx-component-time-input-error` - The refusal's Invalid time status, hidden until the controller shows it
- PART `astryx-component-time-input-error-message` - With the tooltip variant, the refusal's message for assistive technology only
- PART `astryx-component-time-input-alert` - The alert region that announces a refusal
- PART `astryx-component-time-input-live` - The polite live region that says a stepped time
- PART `astryx-component-time-input-glyph-template` - With live_status: the status glyph of one status, which the field's controller stamps in the glyph's place | states: data-status=error|warning|success (always - the status it holds); data-plain (the tooltip variant's glyph for a status with no message)
- WIRING root: `community--astryx-component-time-input` registers; values time, hour_format, seconds, increment, min, max, disabled, loading, invalid, caller_message, entry_error_behavior, described_by, placeholder, hint, am, pm, invalid_text, live; actions morphed on turbo:morph-element | `community--astryx-component-field` targets edge (if live_status)
- WIRING status: `community--astryx-component-field` targets glyph (if live_status)
- WIRING glyph_template: `community--astryx-component-field` targets glyphTemplate
- WIRING box: `community--astryx-component-time-input` actions press on click, reveal on focusin (if disabled_message?), conceal on focusout (if disabled_message?); targets box
- WIRING input: `community--astryx-component-time-input` actions typed on input, keydown on keydown, focused on focus, left on blur; targets input
- WIRING value: `community--astryx-component-time-input` targets value
- WIRING clear: `community--astryx-component-time-input` actions hold on pointerdown, clear on click; targets clear
- WIRING error: `community--astryx-component-time-input` targets error
- WIRING alert: `community--astryx-component-time-input` targets alert
- WIRING live: `community--astryx-component-time-input` targets live
- RULE: value:, min: and max: are ISO times ("14:30" or "14:30:45"); name: posts the ISO time from a hidden field, never the typed text.
- RULE: Listen for community--astryx-component-time-input:change (detail { value }, null when cleared) to act on a time.
- RULE: Leave hour_format: unset so the field follows the locale's clock; set it only when the field itself needs one.
