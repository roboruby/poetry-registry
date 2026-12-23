# community_astryx_component_text_area - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_text_area (`astryx_component_text_area`)

Class: Community::AstryxComponentTextArea::Component - BEM block `community-astryx_component_text_area`.
- `autocomplete:` (string) - The textarea's autocomplete attribute.
- `autofocus:` (boolean) - default false - Focuses the textarea when the page loads.
- `described_by:` (string) - More ids that describe the textarea, after the field's own.
- `description:` (string) - Help text under the label, above the field.
- `disabled:` (boolean) - default false - Dims the field, which keeps its tab stop and reads only; the text does not post.
- `disabled_message:` (string) - With disabled:, why: a tooltip above the field and the textarea's description.
- `html_max_length:` (integer) - The native maxlength, in UTF-16 code units: the browser stops typing there.
- `id:` (string) - The textarea's DOM id: the label's for, and the start of every other id the field renders.
- `label:` (string) - required - The field's label, always rendered for assistive technology.
- `label_hidden:` (boolean) - default false - Keeps the label and the description for assistive technology only.
- `label_tooltip:` (string) - Help shown by an info tip after the label.
- `labelled_by:` (string) - The id of the element that names the textarea: the box renders alone, with no label, description or status.
- `live_status:` (boolean) - default false - The status can change in the browser: a host's script writes the field's status and message values (astryx-component-field's live_status:); not with labelled_by:.
- `loading:` (boolean) - default false - Shows a spinner at the field's end, marks the textarea busy and announces it.
- `max_length:` (integer) - A soft limit in user-perceived characters: shows a counter, and past it the counter and textarea turn to the error look.
- `name:` (string) - The form param the text posts under; absent while disabled.
- `optional:` (boolean) - default false - Shows the Optional mark; it wins over required:.
- `placeholder:` (string) - The textarea's placeholder while empty.
- `readonly:` (boolean) - default false - Shows the text at full strength and posts it, but nothing edits it.
- `required:` (boolean) - default false - Shows the Required mark and sets aria-required on the textarea.
- `rows:` (integer) - default 3 - The visible lines; the height comes from them, not from size:.
- `size:` (symbol) - one of sm|md|lg, default "md" - The inner padding: lg adds block padding; the height is rows:'s.
- `spellcheck:` (boolean) - Sets the textarea's spellcheck attribute; unset, the browser decides.
- `start_icon:` (symbol) - format: icon-name - An icon at the start of the box, by its Lucide name.
- `status:` (symbol) - one of error|warning|success - error, warning or success: the field's edge and the status message's tint.
- `status_message:` (string) - The status's message.
- `status_variant:` (symbol) - one of attached|detached|tooltip, default "attached" - attached tucks the message under the field with a glyph inside it; detached floats it below; tooltip shows only the glyph, a button that shows the message.
- `value:` (string) - The text at load.
- PART `astryx-component-text-area` - The control: the field box and its announcements, inside the field's column | states: data-size=sm|md|lg (always - the inner padding); data-status=error|warning|success (set when status: is); data-disabled (set when disabled: is); data-readonly (set when readonly: is); data-loading (set when loading: is)
- PART `astryx-component-text-area-box` - The bordered field: the icon, the textarea, the end slot and the counter | states: data-start-icon (set with a start icon); data-counter (set with max_length:)
- PART `astryx-component-text-area-icon` - The start icon
- PART `astryx-component-text-area-input` - The textarea
- PART `astryx-component-text-area-end-slot` - The spinner and the status glyph, over the box's top end; the textarea keeps room for what it shows
- PART `astryx-component-text-area-spinner` - The busy spinner while loading:
- PART `astryx-component-text-area-status` - The status glyph (a button with the tooltip variant)
- PART `astryx-component-text-area-counter` - The character count over the box's bottom end; data-over past the limit
- PART `astryx-component-text-area-counter-icon` - The warning mark shown past the limit
- PART `astryx-component-text-area-counter-value` - The count's text
- PART `astryx-component-text-area-error-message` - An error with no message: the words for assistive technology only
- PART `astryx-component-text-area-announcement` - The polite region for a busy start and the characters remaining
- PART `astryx-component-text-area-alert` - The assertive region for the characters over the limit
- PART `astryx-component-text-area-glyph-template` - With live_status: the status glyph of one status, which the field's controller stamps in the glyph's place | states: data-status=error|warning|success (always - the status it holds); data-plain (the tooltip variant's glyph for a status with no message)
- PART `astryx-component-text-area-fallback-template` - With live_status: the hidden words of an error with no message
- WIRING root: `community--astryx-component-text-area` registers; values disabled, readonly, loading, loading_text, limit, counter_format, remaining_one, remaining_other, over_one, over_other | `community--astryx-component-field` targets edge (if live_status?)
- WIRING status: `community--astryx-component-field` targets glyph (if live_status?)
- WIRING glyph_template: `community--astryx-component-field` targets glyphTemplate
- WIRING fallback_template: `community--astryx-component-field` targets statusTemplate
- WIRING box: `community--astryx-component-text-area` actions reveal on focusin (if disabled_message?), conceal on focusout (if disabled_message?); targets box
- WIRING input: `community--astryx-component-text-area` actions typed on input, keydown on keydown; targets input
- WIRING counter: `community--astryx-component-text-area` targets counter
- WIRING counter_value: `community--astryx-component-text-area` targets counterValue
- WIRING announcement: `community--astryx-component-text-area` targets announcement
- WIRING alert: `community--astryx-component-text-area` targets alert
- RULE: value: is the text at load; listen for community--astryx-component-text-area:change (detail { value }) to act on typing.
- RULE: max_length: is a soft counter, never a cut; html_max_length: is the native maxlength. Width is a class on a wrapper (w-100), never an option.
