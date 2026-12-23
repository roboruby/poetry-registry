# community_astryx_component_check_indicator - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_check_indicator (`astryx_component_check_indicator`)

Class: Community::AstryxComponentCheckIndicator::Component - BEM block `community-astryx_component_check_indicator`.
- `disabled:` (boolean) - default false - Dims the mark to the disabled look. Purely visual: the row owns the disabled state.
- `size:` (symbol) - one of sm|md, default "md" - sm or md. Both draw the 16px glyph.
- `state:` (symbol) - one of unchecked|checked, default "unchecked" - checked draws the checkmark; unchecked draws nothing.
- PART `astryx-component-check-indicator` - The 16px box holding the checkmark or the block's content. Carries data-state, data-size and data-disabled
- RULE: Unchecked draws nothing, not even a box: reserve the 16px column in the row's own layout if labels must line up.
- RULE: It is decorative: put the selected state (aria-selected, aria-checked) and the name on the row, never on the indicator.
- RULE: A block replaces the mark with a 16px slot in the accent colour, whatever the state; use it for a spinner or a dot.
