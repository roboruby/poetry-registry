# community_astryx_component_checkbox_input - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_checkbox_input (`astryx_component_checkbox_input`)

Class: Community::AstryxComponentCheckboxInput::Component - BEM block `community-astryx_component_checkbox_input`.
- `checkbox_attributes:` (any) - HTML attributes for the checkbox itself, such as a Stimulus target, merged under the item's own.
- `checked:` (any) - default false - true, false or :indeterminate.
- `description:` (string) - Help text under the label, which also describes the checkbox.
- `disabled:` (boolean) - default false - Dims the box and the label, stops toggling and withholds name:; the checkbox stays focusable.
- `disabled_message:` (string) - With disabled:, why: a tooltip above the box on hover and on keyboard focus.
- `id:` (string) - The checkbox's DOM id, which the label points at; the description's and status's ids start with it.
- `label:` (string) - required - The label's text, always rendered for assistive technology (not with labelled_by:).
- `label_hidden:` (boolean) - default false - Keeps the label and the description for assistive technology only.
- `label_icon:` (symbol) - format: icon-name - An icon before the label's text, by its Lucide name.
- `labelled_by:` (string) - The id of the element that names the checkbox: no label or description column renders, and the box is as with label_hidden:.
- `live_status:` (boolean) - default false - The status can change in the browser: a host's script writes the root's status and message values (astryx-component-field's live_status:); not with labelled_by:.
- `loading:` (boolean) - default false - Puts a spinner over the box and refuses every toggle.
- `name:` (string) - The form name: the checkbox then submits value: when checked and unchecked_value: when not.
- `optional:` (boolean) - default false - Adds the "∙ Optional" mark; it wins over required:.
- `read_only:` (boolean) - default false - Shows the state at full strength and refuses every toggle.
- `required:` (boolean) - default false - Adds the "∙ Required" mark and sets aria-required.
- `size:` (symbol) - one of sm|md, default "md" - md (a 24px box) or sm (20px).
- `status:` (symbol) - one of error|warning|success - error, warning or success; error sets aria-invalid on the checkbox.
- `status_message:` (string) - The status's message, shown in a tinted box under the row.
- `unchecked_value:` (string) - default "0" - What it submits when not; nil submits nothing, the checkbox-array idiom (name: "topics[]").
- `value:` (string) - default "1" - What the checkbox submits when checked.
- `width:` (any) - The whole field's width: a number of pixels, or a number with px, rem, em, %, ch or vw ("100%").
- PART `astryx-component-checkbox-input` - The root: the row, the status under it and the disabled message's hidden copy | states: data-size=sm|md (always - the box's size); data-disabled=true (set when disabled: is); data-read-only=true (set when read_only: is); data-loading=true (set when loading: is); data-label-hidden=true (set when label_hidden: is); data-astryx-component-checkbox-input-width (set when width: is: the name its <style> block is scoped to) | vars: --astryx-component-checkbox-input-edge (The unchecked box's edge, the foreground at 45% over the background)
- PART `astryx-component-checkbox-input-row` - The box and the label column side by side, with the class astryx-component-checkbox-input-row; with a disabled message it is the tooltip's trigger and takes its slot (tooltip-trigger)
- PART `astryx-component-checkbox-input-box` - Holds Poetry's checkbox and its hidden inputs, the marks and the spinner
- PART `astryx-component-checkbox-input-marks` - The original's check and bar over the box, shown from the checkbox's state
- PART `astryx-component-checkbox-input-spinner` - While loading, the spinner over the box
- PART `astryx-component-checkbox-input-text` - The label column: the label and the description under it
- PART `astryx-component-checkbox-input-label` - The label pointing at the checkbox: an icon, the text and the field item's mark
- PART `astryx-component-checkbox-input-description` - The description; a click on it toggles the checkbox
- PART `astryx-component-checkbox-input-status-template` - With live_status: the message box of one status, which the field's controller stamps | states: data-status=error|warning|success (always - the status it holds)
- PART `astryx-component-checkbox-input-reason` - The disabled message's hidden copy, named by the checkbox's aria-describedby
- WIRING root: `community--astryx-component-checkbox-input` registers | `community--astryx-component-field` registers (if live?); values status (if live?), message (if live?); actions morphed on turbo:morph-element (if live?) | `community--astryx-component-checkbox-input` values live
- WIRING status_template: `community--astryx-component-field` targets statusTemplate
- WIRING description: `community--astryx-component-checkbox-input` actions forward on click
- RULE: label: is always required; label_hidden: true keeps it for assistive technology only, where the row around the box names it.
- RULE: checked: is true, false or :indeterminate (a select-all box over a partial selection); no gesture produces :indeterminate.
- RULE: Give it name: to submit it with a form: Rails' "1" when checked and "0" when not, or value: and unchecked_value:. A disabled checkbox submits nothing.
- RULE: A group that posts name[]=value takes name: "name[]", a value: on each box and unchecked_value: nil.
- RULE: Explain a disabled checkbox with disabled_message:, never by wrapping it in a tooltip.
- RULE: A setting that takes effect at once is a switch, not a checkbox.
