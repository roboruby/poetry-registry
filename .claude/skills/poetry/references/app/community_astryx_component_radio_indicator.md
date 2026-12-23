# community_astryx_component_radio_indicator - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_radio_indicator (`astryx_component_radio_indicator`)

Class: Community::AstryxComponentRadioIndicator::Component - BEM block `community-astryx_component_radio_indicator`.
- `disabled:` (boolean) - default false - Dims the circle to the disabled look. Purely visual: the control owns the disabled state.
- `size:` (symbol) - one of sm|md, default "md" - md is 24px, sm is 20px.
- `state:` (symbol) - one of unchecked|checked, default "unchecked" - unchecked is an empty circle, checked draws the dot.
- PART `astryx-component-radio-indicator` - The circle. Carries data-state, data-size and data-disabled
- PART `astryx-component-radio-indicator-dot` - The dot, drawn when the state is checked
- RULE: It is decorative: put the checked state (aria-checked, checked) and the name on the control, never on the indicator.
- RULE: state is :checked or :unchecked; a radio has no indeterminate state.
- RULE: md is 24px and sm is 20px; there is no other size.
- RULE: Put data-astryx-indicator-scope on an enabled row to tint the circle on the row's hover.
