# community_astryx_component_checkbox_indicator - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_checkbox_indicator (`astryx_component_checkbox_indicator`)

Class: Community::AstryxComponentCheckboxIndicator::Component - BEM block `community-astryx_component_checkbox_indicator`.
- `disabled:` (boolean) - default false - Dims the box to the disabled look. Purely visual: the control owns the disabled state.
- `size:` (symbol) - one of sm|md, default "md" - md is 24px, sm is 20px.
- `state:` (symbol) - one of unchecked|checked|indeterminate, default "unchecked" - unchecked is an empty box, checked draws the check, indeterminate draws the bar.
- PART `astryx-component-checkbox-indicator` - The box. Carries data-state, data-size and data-disabled
- PART `astryx-component-checkbox-indicator-check` - The checkmark, drawn when the state is checked
- PART `astryx-component-checkbox-indicator-dash` - The bar, drawn when the state is indeterminate
- RULE: It is decorative: put the checked state (aria-checked, checked) and the name on the control, never on the indicator.
- RULE: md is 24px and sm is 20px; there is no other size.
- RULE: Put data-astryx-indicator-scope on an enabled row to tint the box on the row's hover.
