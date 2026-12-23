# community_astryx_component_field - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_field (`astryx_component_field`)

Class: Community::AstryxComponentField::Component - BEM block `community-astryx_component_field`.
Content block REQUIRED (the control, spreading field.control_attributes) - a blockless call raises.
- `description:` (string) - Help text under the label, above the control.
- `disabled:` (boolean) - default false - Dims the label; disable the control itself too (poetry_input's disabled:).
- `group:` (boolean) - default false - The control is a group (a radio group, a list of checkboxes): the label is a span and the control names itself with aria-labelledby.
- `id:` (string) - required - The control's DOM id: the label's for, and the start of the description's, status's and label's ids.
- `label:` (string) - required - The label's text, always rendered for assistive technology.
- `label_hidden:` (boolean) - default false - Keeps the label and the description for assistive technology only.
- `label_icon:` (symbol) - format: icon-name - An icon before the label's text, by its Lucide name.
- `label_tooltip:` (string) - Help shown by an info tip after the label, named "About <label>".
- `live_status:` (boolean) - default false - The status can change in the browser: the field renders each status's message box in a <template> and a controller that stamps it when a host writes the root's status and message values.
- `optional:` (boolean) - default false - Shows the Optional mark; it wins over required:.
- `required:` (boolean) - default false - Shows the Required mark and sets aria-required on the control.
- `status:` (symbol) - one of error|warning|success - The status: error, warning or success; error sets aria-invalid on the control.
- `status_message:` (string) - The status's message, shown in a tinted box.
- `status_variant:` (symbol) - one of attached|detached|tooltip, default "attached" - attached tucks the message under the control; detached floats it with a glyph; tooltip shows no box and keeps the message for assistive technology.
- PART `field` - Poetry's field as the root: the label, the description, the control and the status in one column | states: data-orientation=vertical (always - vertical, the orientation a form layout reaches); data-invalid=true|false (always - true when status: is error); data-label-hidden=true (set when label_hidden: is)
- PART `field-label` - The label (a span with group:): icon, text and mark | states: data-disabled=true (set when disabled: is)
- PART `astryx-component-field-label-row` - With label_tooltip: the row holding the label and its info tip
- PART `astryx-component-field-mark` - The "∙ Required" or "∙ Optional" mark inside the label | states: data-mark=required|optional (always - which mark)
- PART `astryx-component-field-description` - The description under the label
- PART `astryx-component-field-control` - Attached: the column holding the control and the status tucked under it
- PART `astryx-component-field-message` - The tooltip variant's message, for assistive technology only
- PART `astryx-component-field-status-template` - With live_status: the message box of one status, which the controller stamps in the box's place | states: data-status=error|warning|success (always - the status it holds)
- WIRING root: `community--astryx-component-field` registers (if live_status); values status (if live_status), message (if live_status); actions morphed on turbo:morph-element (if live_status)
- WIRING status_template: `community--astryx-component-field` targets statusTemplate
- RULE: Spread field.control_attributes on the control in the block: never hand-write its id, aria-describedby or aria-invalid.
- RULE: An attached status (the default) suits a bordered control of fixed height; use status_variant: :detached under checkboxes, switches and sliders.
- RULE: Pass required: true on every required field: inside a form layout whose default_optionality: is :required its mark hides, and aria-required stays.
- RULE: A status set in the browser: pass live_status: true and write the root's status and message values from the host's script; never copy a status's markup in.
