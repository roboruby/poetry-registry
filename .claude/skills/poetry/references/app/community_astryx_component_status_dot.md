# community_astryx_component_status_dot - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_status_dot (`astryx_component_status_dot`)

Class: Community::AstryxComponentStatusDot::Component - BEM block `community-astryx_component_status_dot`.
- `label:` (string) - The status, as the dot's accessible name. Always give it.
- `pulsing:` (boolean) - default false - Fade the dot between full and half strength every 2s; still under reduced motion.
- `tooltip:` (string) - Text shown on hover above the dot, 4px away. Blank shows none.
- `variant:` (symbol) - one of success|warning|error|accent|neutral, default "neutral" - success, warning, error, accent or neutral.
- PART `astryx-component-status-dot` - The dot: a span with role img, 8px by 8px. With tooltip: it is the tooltip's trigger (slot tooltip-trigger), found by its class | states: data-variant=success|warning|error|accent|neutral (always); data-pulsing (set while the dot pulses)
- PART `astryx-component-status-dot-icon` - The block's icon, drawn in the dot's field and hidden from assistive tech
- RULE: Colour alone does not carry meaning: put the dot beside visible text that says the status, or pass a different icon block per variant.
- RULE: label: is required: it names the dot for a screen reader. Make it the status (Online), not the word dot.
- RULE: tooltip: puts the dot in a div, so it cannot sit inside a <p>; use a flex row or a span row round it.
