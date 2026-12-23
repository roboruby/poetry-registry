# community_cult_ui_grid_beam - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_grid_beam (`cult_ui_grid_beam`)

Class: Community::CultUiGridBeam::Component - BEM block `community-cult_ui_grid_beam`.
- `active:` (boolean) - default true - Whether the beams run; turned off, they fade out over 0.6 seconds.
- `breathe:` (boolean) - default true - The beams' length swells and eases on a slow wave.
- `color_variant:` (symbol) - default "colorful" - The beams' palette: colorful, mono, ocean or sunset.
- `cols:` (integer) - default 4 - How many columns the dividers make (at least 2).
- `duration:` (float) - default 3.0 - Seconds a row's beam takes to cross the box; a column's takes a fifth longer.
- `rows:` (integer) - default 3 - How many rows the dividers make (at least 2); a beam runs on each inner line.
- `strength:` (float) - default 1.0 - Multiplies every beam's and flare's opacity.
- `theme:` (symbol) - default "dark" - Which set of the palette the beams take: :dark (the original's default, brighter beams for a dark surface), :light, or :auto (dark under a .dark ancestor, light otherwise).
- PART `cult-ui-grid-beam` - The positioned box the grid fills; its corners and border come from class: | states: data-color-variant=colorful|mono|ocean|sunset (the palette the beams take)
- PART `cult-ui-grid-beam-layer` - The decorative layer over the whole box: dividers and canvas
- PART `cult-ui-grid-beam-dividers` - The SVG of the grid's inner lines, in the theme's border colour
- PART `cult-ui-grid-beam-canvas` - The canvas the beams and flares are drawn on, over the dividers
- PART `cult-ui-grid-beam-content` - The content above the beams
- WIRING root: `community--cult-ui-grid-beam` registers; values rows, cols, color_variant, theme, active, duration, strength, breathe
- WIRING dividers: `community--cult-ui-grid-beam` targets dividers
- WIRING canvas: `community--cult-ui-grid-beam` targets canvas
- RULE: A decorative grid of beams behind content: lay the block's content out in the same rows: and cols: (a CSS grid of equal tracks) so the cells line up with the dividers.
- RULE: theme: :dark is the original's default; pass theme: :auto on a page that switches schemes, so the beams take the light palette unless a .dark ancestor is present.
- RULE: With an id:, page controls drive it at once: data-cult-ui-grid-beam-for: the id (several ids, separated by spaces) and data-cult-ui-grid-beam-option: an option's name, on a poetry_toggle_group, poetry_slider, poetry_switch, poetry_select, an input, or a poetry_button (a value: sets the option to it, no value flips a true or false option).
