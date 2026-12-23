# community_astryx_component_switch - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_switch (`astryx_component_switch`)

Class: Community::AstryxComponentSwitch::Component - BEM block `community-astryx_component_switch`.
- `checked:` (boolean) - default false - Whether the switch is on.
- `description:` (string) - Help text under the label, which also describes the switch.
- `disabled:` (boolean) - default false - Dims the switch and the label, stops toggling and withholds name:; the switch stays focusable.
- `disabled_message:` (string) - With disabled:, why: a tooltip above the switch on hover and on keyboard focus.
- `id:` (string) - The switch's DOM id, which the label points at; the description's and status's ids start with it.
- `label:` (string) - required - The label's text, always rendered for assistive technology.
- `label_hidden:` (boolean) - default false - Keeps the label and the description for assistive technology only.
- `label_icon:` (symbol) - format: icon-name - An icon before the label's text, by its Lucide name.
- `label_position:` (symbol) - one of start|end, default "end" - start puts the label before the switch, end after it.
- `label_spacing:` (symbol) - one of hug|spread, default "hug" - hug keeps the label beside the switch; spread pushes them to opposite ends of the field.
- `label_tooltip:` (string) - Help shown by an info tip after the label, named "About <label>".
- `labelled_by:` (string) - The id of the element that names the switch: no label or description column renders.
- `loading:` (boolean) - default false - Draws a spinner in the thumb and refuses every toggle.
- `name:` (string) - The form name: the switch then submits value: when on and unchecked_value: when off.
- `optional:` (boolean) - default false - Adds the "∙ Optional" mark; it wins over required:.
- `required:` (boolean) - default false - Adds the "∙ Required" mark and sets aria-required.
- `size:` (symbol) - one of sm|md, default "md" - md (a 40x24 track) or sm (32x20).
- `status:` (symbol) - one of error|warning|success - error, warning or success; error sets aria-invalid on the switch.
- `status_message:` (string) - The status's message, shown in a tinted box under the row.
- `switch_attributes:` (any) - HTML attributes for the switch itself, such as a Stimulus action, merged under the item's own.
- `unchecked_value:` (string) - default "0" - What it submits when off; nil submits nothing.
- `value:` (string) - default "1" - What the switch submits when on.
- `width:` (any) - The whole field's width: a number of pixels, or a number with px, rem, em, %, ch or vw ("100%").
- PART `astryx-component-switch` - The root: the row, the status under it and the disabled message's hidden copy | states: data-size=sm|md (always - the track's size); data-label-position=start|end (always); data-label-spacing=hug|spread (always); data-disabled=true (set when disabled: is); data-loading=true (set when loading: is); data-label-hidden=true (set when label_hidden: is); data-astryx-component-switch-width (set when width: is: the name its <style> block is scoped to) | vars: --astryx-component-switch-off (The off track's fill, the foreground at 20%)
- PART `astryx-component-switch-row` - The switch and the label column side by side, with the class astryx-component-switch-row; with a disabled message it is the tooltip's trigger and takes its slot (tooltip-trigger)
- PART `astryx-component-switch-box` - Holds Poetry's switch and its hidden inputs and the loading spinner
- PART `astryx-component-switch-spinner` - While loading, the spinner over the thumb
- PART `astryx-component-switch-status` - While loading, the visually hidden "Loading" announcement
- PART `astryx-component-switch-text` - The label column: the label row and the description under it
- PART `astryx-component-switch-label-row` - The label and its info tip
- PART `astryx-component-switch-label` - The label pointing at the switch: an icon, the text and the field item's mark
- PART `astryx-component-switch-description` - The description; a click on it toggles the switch
- PART `astryx-component-switch-reason` - The disabled message's hidden copy, named by the switch's aria-describedby
- WIRING root: `community--astryx-component-switch` registers
- WIRING description: `community--astryx-component-switch` actions forward on click
- RULE: label: is always required; label_hidden: true keeps it for assistive technology only, where the row around the switch names it.
- RULE: Give it name: to submit it with a form: Rails' "1" when on and "0" when off, or value: and unchecked_value:. A disabled switch submits nothing.
- RULE: A change applies at once: post the form from the change event, or listen for poetry:switch:change. A choice that waits for a Save button is a checkbox.
- RULE: Explain a disabled switch with disabled_message:, never by wrapping it in a tooltip.
- RULE: A busy switch takes loading: true and refuses every toggle until the host renders it again.
