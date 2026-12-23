# community_astryx_component_text_input - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_text_input (`astryx_component_text_input`)

Class: Community::AstryxComponentTextInput::Component - BEM block `community-astryx_component_text_input`.
- `autocomplete:` (string) - The input's autocomplete attribute.
- `autofocus:` (boolean) - default false - Focuses the input when the page loads.
- `clear:` (boolean) - default false - Shows a clear button at the field's end while text is set.
- `described_by:` (string) - More ids that describe the input, after the field's own.
- `description:` (string) - Help text under the label, above the field.
- `disabled:` (boolean) - default false - Dims the field, which keeps its tab stop and reads only; the text does not post.
- `disabled_message:` (string) - With disabled:, why: a tooltip above the field and the input's description.
- `id:` (string) - The input's DOM id: the label's for, and the start of every other id the field renders.
- `input_attributes:` (any) - HTML attributes for the <input> itself (a role, aria-*, inputmode, data-*), joined to the port's own: its id, name, type, value, readonly and aria-disabled, -invalid, -required, -busy and -labelledby win, aria-describedby takes these ids after its own, class, data-controller and data-action join.
- `label:` (string) - required - The field's label, always rendered for assistive technology (with labelled_by:, only in the clear button's name).
- `label_hidden:` (boolean) - default false - Keeps the label and the description for assistive technology only.
- `label_tooltip:` (string) - Help shown by an info tip after the label.
- `labelled_by:` (string) - The id of the element that names the input: the box renders alone, with no label, description or status.
- `live_status:` (boolean) - default false - The status can change in the browser: a host's script writes the field's status and message values (astryx-component-field's live_status:); not with labelled_by:.
- `loading:` (boolean) - default false - Shows a spinner at the field's end, marks the input busy and announces it.
- `name:` (string) - The form param the text posts under; absent while disabled.
- `optional:` (boolean) - default false - Shows the Optional mark; it wins over required:.
- `placeholder:` (string) - The input's placeholder while empty.
- `readonly:` (boolean) - default false - Shows the text at full strength and posts it, but nothing edits it.
- `required:` (boolean) - default false - Shows the Required mark and sets aria-required on the input.
- `size:` (symbol) - one of sm|md|lg, default "md" - The field's height: sm 28px, md 32px, lg 36px.
- `spellcheck:` (boolean) - Sets the input's spellcheck attribute; unset, the browser decides.
- `start_icon:` (symbol) - format: icon-name - An icon at the start of the box, by its Lucide name.
- `status:` (symbol) - one of error|warning|success - error, warning or success: the field's edge and the status message's tint.
- `status_message:` (string) - The status's message.
- `status_variant:` (symbol) - one of attached|detached|tooltip, default "attached" - attached tucks the message under the field with a glyph inside it; detached floats it below; tooltip shows only the glyph, a button that shows the message.
- `type:` (symbol) - one of text|password|email|search|tel|url, default "text" - The input's type: text, password, email, search, tel or url.
- `value:` (string) - The text at load.
- PART `astryx-component-text-input` - The control: the field box and its announcement, inside the field's column | states: data-size=sm|md|lg (always - the field's height); data-status=error|warning|success (set when status: is); data-disabled (set when disabled: is); data-readonly (set when readonly: is); data-loading (set when loading: is); data-has-value (text is set (the controller flips it))
- PART `astryx-component-text-input-box` - The bordered field: the icon, the input, the spinner, the clear button and the glyph
- PART `astryx-component-text-input-icon` - The start icon
- PART `astryx-component-text-input-input` - The text input, wearing input_attributes:
- PART `astryx-component-text-input-spinner` - The busy spinner while loading:
- PART `astryx-component-text-input-clear` - The clear button, shown while text is set
- PART `astryx-component-text-input-status` - The status glyph (a button with the tooltip variant)
- PART `astryx-component-text-input-error-message` - An error with no message: the words for assistive technology only
- PART `astryx-component-text-input-announcement` - The polite region that announces a busy start
- PART `astryx-component-text-input-glyph-template` - With live_status: the status glyph of one status, which the field's controller stamps in the glyph's place | states: data-status=error|warning|success (always - the status it holds); data-plain (the tooltip variant's glyph for a status with no message)
- PART `astryx-component-text-input-fallback-template` - With live_status: the hidden words of an error with no message
- WIRING root: `community--astryx-component-text-input` registers; values disabled, loading, loading_text | `community--astryx-component-field` targets edge (if live_status?)
- WIRING status: `community--astryx-component-field` targets glyph (if live_status?)
- WIRING glyph_template: `community--astryx-component-field` targets glyphTemplate
- WIRING fallback_template: `community--astryx-component-field` targets statusTemplate
- WIRING box: `community--astryx-component-text-input` actions press on click, reveal on focusin (if disabled_message?), conceal on focusout (if disabled_message?); targets box
- WIRING input: `community--astryx-component-text-input` actions typed on input, keydown on keydown; targets input
- WIRING clear: `community--astryx-component-text-input` actions hold on pointerdown, clear on click; targets clear
- WIRING announcement: `community--astryx-component-text-input` targets announcement
- RULE: value: is the text at load; listen for community--astryx-component-text-input:change (detail { value }) to act on typing.
- RULE: type: is text, password, email, search, tel or url; width is a class on a wrapper (w-75), never an option.
- RULE: Attributes for the <input> itself (role: "combobox", aria-controls, inputmode) go in input_attributes:; other keywords land on the control's root.
