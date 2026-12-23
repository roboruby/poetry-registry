# community_astryx_component_spinner - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_spinner (`astryx_component_spinner`)

Class: Community::AstryxComponentSpinner::Component - BEM block `community-astryx_component_spinner`.
- `label:` (string) - Visible text under the spinner, which also names the progressbar. Blank shows none.
- `shade:` (symbol) - one of default|subtle|on_media|inherit, default "default" - default (the theme's primary), subtle (muted text), on_media (white, for images and dark fills) or inherit (the surrounding text colour).
- `size:` (symbol) - one of sm|md|lg|xl, default "md" - sm, md, lg or xl: a ring of 10, 14, 18 or 28 px.
- PART `astryx-component-spinner` - The root: the progressbar, or the column holding it and its label. Carries data-size and data-shade
- PART `astryx-component-spinner-ring` - The progressbar inside the column, when there is a label
- PART `astryx-component-spinner-track` - The SVG that draws the full track ring
- PART `astryx-component-spinner-rotor` - The span that turns, holding the arc
- PART `astryx-component-spinner-arc` - The arc circle
- PART `astryx-component-spinner-label` - The visible label
- RULE: It is for a wait of unknown length (a fetch, a submit); content of known shape is a skeleton instead.
- RULE: Pick shade: :inherit inside coloured text (a button), :on_media over an image or a dark fill; the default follows the theme's primary.
- RULE: label: puts visible text under the ring and names the progressbar; without it the name is "Loading".
- RULE: It never shrinks in a flex row, and it keeps turning under reduced motion, at a slower pace.
