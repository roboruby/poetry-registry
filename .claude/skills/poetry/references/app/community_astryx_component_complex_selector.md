# community_astryx_component_complex_selector - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_complex_selector (`astryx_component_complex_selector`)

Class: Community::AstryxComponentComplexSelector::Component - BEM block `community-astryx_component_complex_selector`.
Content block REQUIRED (the panel's content, marking its choices with selector.choice_attributes) - a blockless call raises.
- `alignment:` (symbol) - one of start|center|end, default "start" - The panel's alignment along that side: start, center or end.
- `content_class:` (string) - Classes on the panel: the popover restyle's padding steps and widths (astryx-component-popover-padding-0, astryx-component-popover-width-80).
- `control_class:` (string) - Classes on the trigger's box, such as its width (w-70).
- `description:` (string) - Help text under the label, above the trigger.
- `disabled:` (boolean) - default false - Dims the field; the trigger keeps its tab stop (aria-disabled) and opens nothing.
- `disabled_message:` (string) - With disabled:, why: a tooltip above the trigger and its description.
- `id:` (string) - required - The trigger's DOM id: the label's for, and the start of the field's other ids.
- `label:` (string) - required - The field's label, which also names the panel.
- `label_hidden:` (boolean) - default false - Keeps the label and the description for assistive technology only.
- `label_tooltip:` (string) - Help shown by an info tip after the label.
- `loading:` (boolean) - default false - Shows a spinner in the trigger and sets aria-busy.
- `name:` (string) - The form param the chosen value posts under, from a hidden field.
- `optional:` (boolean) - default false - Shows the Optional mark; it wins over required:.
- `placeholder:` (string) - What the trigger shows while trigger_label: is blank ("Select…").
- `placement:` (symbol) - one of below|above|start|end, default "below" - Where the panel opens: below, above, start or end.
- `required:` (boolean) - default false - Shows the Required mark and sets aria-required on the trigger.
- `size:` (symbol) - one of sm|md|lg, default "md" - The trigger's height: sm 28px, md 32px, lg 36px.
- `start_icon:` (symbol) - format: icon-name - An icon at the trigger's start, by its Lucide name.
- `status:` (symbol) - one of error|warning|success - error, warning or success: its glyph takes the chevron's place.
- `status_message:` (string) - The status's message.
- `status_variant:` (symbol) - one of attached|detached|tooltip, default "attached" - attached tucks the message under the trigger (detached for secondary and ghost); detached floats it below; tooltip shows only the glyph, a button that shows the message.
- `trigger_label:` (string) - What the closed trigger shows for the chosen value.
- `value:` (string) - The chosen value: the hidden field's, and the one choices are marked against.
- `variant:` (symbol) - one of input|secondary|ghost, default "input" - input draws a text input's edge; secondary the neutral fill of a secondary button; ghost no fill until hovered.
- PART `astryx-component-complex-selector` - The control: the trigger's box, its panel and the hidden value, inside the field's column | states: data-size=sm|md|lg (always - the trigger's height); data-variant=input|secondary|ghost (always - the trigger's look); data-status=error|warning|success (set when status: is); data-disabled (set when disabled: is); data-placeholder (the trigger shows the placeholder (the controller flips it))
- PART `astryx-component-complex-selector-box` - The bordered box round the trigger: the popover's anchor
- PART `astryx-component-complex-selector-start` - The start icon
- PART `popover-trigger` - The trigger, a button with role=combobox (aria-expanded while the panel is open) whose hit area covers the box; Poetry's popover finds it by this slot
- PART `astryx-component-complex-selector-text` - The chosen label or the placeholder, cut with an ellipsis
- PART `astryx-component-complex-selector-spinner` - With loading: the spinner
- PART `astryx-component-complex-selector-status` - The status glyph (a button with the tooltip variant)
- PART `astryx-component-complex-selector-chevron` - The chevron, turned up while the panel is open
- PART `astryx-component-complex-selector-input` - The hidden field posting the chosen value under name:
- PART `astryx-component-complex-selector-panel` - The panel: Poetry's popover content wearing the popover restyle, holding the block
- WIRING root: `community--astryx-component-complex-selector` (unless disabled) registers; values value, label; actions keydown on keydown, opened on poetry:popover:open, closed on poetry:popover:closed
- WIRING box: `poetry--core--popper` targets anchor
- WIRING trigger: `community--astryx-component-complex-selector` (unless disabled) targets trigger
- WIRING text: `community--astryx-component-complex-selector` (unless disabled) targets text
- WIRING input: `community--astryx-component-complex-selector` (unless disabled) targets input
- RULE: The block is the panel: mark each control that chooses with **selector.choice_attributes(value:, label:); never wire poetry--core--popover#close on a control inside it, the panel moves to the end of body.
- RULE: trigger_label: is what the closed trigger shows for value:; keep the two in step on the server, and give each choice the same text as value_content: when it differs from its label.
- RULE: A radio marked with choice_attributes is a draft: pair it with a control carrying **selector.apply_attributes.
- RULE: A script in the panel chooses with a bubbling community--astryx-component-complex-selector:choose event, detail { value, label }; add close: false to commit and keep the panel open.
- RULE: Listen for community--astryx-component-complex-selector:change (detail { value, label }) to act on a choice.
