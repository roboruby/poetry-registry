# community_astryx_component_number_input - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_number_input (`astryx_component_number_input`)

Class: Community::AstryxComponentNumberInput::Component - BEM block `community-astryx_component_number_input`.
- `autocomplete:` (string) - The input's autocomplete attribute.
- `autofocus:` (boolean) - default false - Focuses the input when the page loads.
- `clear:` (boolean) - default false - Shows a clear button at the field's end while a number is set.
- `described_by:` (string) - More ids that describe the input, after the field's own.
- `description:` (string) - Help text under the label, above the field.
- `disabled:` (boolean) - default false - Dims the field, which keeps its tab stop and reads only; the number does not post. A host's script may flip it on the root's disabled value.
- `disabled_message:` (string) - Why the field is disabled: a tooltip above the field and the input's description, while it is disabled.
- `fraction_digits:` (integer) - The digits after the point at rest, 0 to 20 (2 writes 19 as "19.00"), with or without value_format:; focused, the plain number.
- `id:` (string) - The input's DOM id: the label's for, and the start of every other id the field renders.
- `integer_only:` (boolean) - default false - Refuses a fraction and steps by whole numbers.
- `label:` (string) - required - The field's label, always rendered for assistive technology (with labelled_by:, only in the buttons' names).
- `label_hidden:` (boolean) - default false - Keeps the label and the description for assistive technology only.
- `label_icon:` (symbol) - format: icon-name - An icon before the label's text, by its Lucide name.
- `label_tooltip:` (string) - Help shown by an info tip after the label.
- `labelled_by:` (string) - The id of the element that names the input: the box renders alone, with no label, description or status.
- `live_status:` (boolean) - default false - The status can change in the browser: a host's script writes the field's status and message values (astryx-component-field's live_status:); not with labelled_by:.
- `max:` (float) - The greatest number; a larger entry commits at it.
- `min:` (float) - The least number; a smaller entry commits at it.
- `name:` (string) - The form param the committed number posts under, from a hidden field; empty when none is set.
- `optional:` (boolean) - default false - Shows the Optional mark; it wins over required:.
- `placeholder:` (string) - The input's placeholder while empty.
- `readonly:` (boolean) - default false - Shows the number at full strength and posts it, but nothing edits or steps it.
- `required:` (boolean) - default false - Shows the Required mark and sets aria-required on the input.
- `size:` (symbol) - one of sm|md|lg, default "md" - The field's height: sm 28px, md 32px, lg 36px.
- `start_icon:` (symbol) - format: icon-name - An icon at the start of the box, by its Lucide name; with_start_content takes its place.
- `status:` (symbol) - one of error|warning|success - error, warning or success: the field's edge and the status message's tint.
- `status_message:` (string) - The status's message.
- `status_variant:` (symbol) - one of attached|detached|tooltip, default "attached" - attached tucks the message under the field with a glyph inside it; detached floats it below; tooltip shows only the glyph, a button that shows the message.
- `step:` (float) - default 1.0 - What ArrowUp, ArrowDown, the wheel and the steppers add, on a grid from min:.
- `steppers:` (boolean) - default false - Shows the column of increment and decrement buttons at the end, for a fine pointer.
- `units:` (string) - A unit written muted at the box's end ("%", "GB").
- `value:` (any) - The number; nil leaves the field empty.
- `value_format:` (string) - The number at rest in words, a template holding %{value} ("%{value} items"); focused, the plain number.
- `wheel:` (boolean) - default true - The wheel over the focused input steps the number.
- `width:` (any) - The whole field's width (label, box and status): a number of pixels, or a number with px, rem, em, %, ch or vw; it never outgrows its container.
Slots: start_content (Content at the start of the box in start_icon:'s place, a string (with_start_content("X")) or a block: a letter that names an axis, a symbol. Decorative and hidden from assistive technology.; with_start_content yields NOTHING to the block - no |param|, write content directly).
- PART `astryx-component-number-input` - The control: the field box, the hidden value and the refusal's status, inside the field's column | states: data-size=sm|md|lg (always - the field's height); data-status=error|warning|success (set when status: is); data-disabled (set when disabled: is, and while the root's disabled value is true (the controller follows it)); data-readonly (set when readonly: is); data-steppers (set when steppers: is); data-has-value (a number is set (the controller flips it)); data-rejected (the typed text is refused (the controller sets it)); data-own-error (the refusal shows its own Invalid number status (the controller sets it))
- PART `astryx-component-number-input-box` - The bordered field: the icon, the input, the units, the clear button, the glyphs and the steppers
- PART `astryx-component-number-input-icon` - The start: start_icon:'s icon or with_start_content's content, aria-hidden
- PART `astryx-component-number-input-input` - The text input, a spinbutton
- PART `astryx-component-number-input-units` - The units at the box's end
- PART `astryx-component-number-input-clear` - The clear button, shown while a number is set
- PART `astryx-component-number-input-status` - The host's status glyph (a button with the tooltip variant)
- PART `astryx-component-number-input-invalid-glyph` - The refusal's error glyph, shown in place of the host's
- PART `astryx-component-number-input-steppers` - The stepper column at the box's end
- PART `astryx-component-number-input-increment` - The increment button, aria-disabled at the greatest number or while disabled or read only
- PART `astryx-component-number-input-decrement` - The decrement button, aria-disabled at the least number or while disabled or read only
- PART `astryx-component-number-input-value` - The hidden field posting the committed number under name:, disabled (posting nothing) while the field is
- PART `astryx-component-number-input-width` - With width: the width's <style> block, scoped to the field
- PART `astryx-component-number-input-error` - The refusal's Invalid number status, hidden until the controller shows it
- PART `astryx-component-number-input-error-message` - With the tooltip variant, the refusal's message for assistive technology only
- PART `astryx-component-number-input-alert` - The alert region that announces a refusal
- PART `astryx-component-number-input-glyph-template` - With live_status: the status glyph of one status, which the field's controller stamps in the glyph's place | states: data-status=error|warning|success (always - the status it holds); data-plain (the tooltip variant's glyph for a status with no message)
- WIRING root: `community--astryx-component-number-input` registers; values number, min (if), max (if), step, integer_only, value_format (if), fraction_digits (if), clearable, wheel, disabled, readonly, invalid, caller_message, described_by, locale, invalid_text, live; actions morphed on turbo:morph-element | `community--astryx-component-field` targets edge (if live_status?)
- WIRING status: `community--astryx-component-field` targets glyph (if live_status?)
- WIRING glyph_template: `community--astryx-component-field` targets glyphTemplate
- WIRING box: `community--astryx-component-number-input` actions press on click, hover on pointermove (if reason?), reveal on focusin (if reason?), conceal on focusout (if reason?); targets box
- WIRING input: `community--astryx-component-number-input` actions typed on input, keydown on keydown, focused on focus, left on blur; targets input
- WIRING increment: `community--astryx-component-number-input` actions grip on pointerdown, release on pointerup, lose on pointercancel, lose on lostpointercapture, menu on contextmenu, tap on click; targets increment
- WIRING decrement: `community--astryx-component-number-input` actions grip on pointerdown, release on pointerup, lose on pointercancel, lose on lostpointercapture, menu on contextmenu, tap on click; targets decrement
- WIRING value: `community--astryx-component-number-input` targets value
- WIRING clear: `community--astryx-component-number-input` actions hold on pointerdown, clear on click; targets clear
- WIRING error: `community--astryx-component-number-input` targets error
- WIRING alert: `community--astryx-component-number-input` targets alert
- RULE: value:, min:, max: and step: are numbers; name: posts the committed number from a hidden field, never the typed text.
- RULE: Listen for community--astryx-component-number-input:change (detail { value }, null when cleared) to act on a number.
- RULE: value_format: is a template holding %{value} ("%{value} items"); units: is a short unit shown at the box's end ("%").
- RULE: fraction_digits: 2 keeps a whole number's cents at rest ("$19.00"); width: is pixels or a length ("100%") for the whole field.
- RULE: To change the bounds or disable the field in the browser, write the root's data-community--astryx-component-number-input-min-value, -max-value or -disabled-value; nothing else.
- RULE: start_icon: takes a Lucide name; other start content (a letter, a symbol) is with_start_content("X") or a block. It is decorative and hidden from assistive technology: the label names the input, so never put a control there.
