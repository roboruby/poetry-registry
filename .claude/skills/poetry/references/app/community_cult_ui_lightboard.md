# community_cult_ui_lightboard - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_lightboard (`cult_ui_lightboard`)

Class: Community::CultUiLightboard::Component - BEM block `community-cult_ui_lightboard`.
- `colors:` (any) - Colours by light state, any CSS colour: draw_line (painted lights), background (the rows round the letters), text_dim (the letters), text_bright (the band behind them). Each one not given keeps the original's.
- `draw_state:` (integer) - default 2 - The state a stroke paints: 0 background, 1 text_dim, 2 draw_line, 3 text_bright.
- `drawing:` (boolean) - default false - Lets a press and a drag paint lights in the draw state's colour.
- `font:` (symbol) - default "default" - The font: :default (A to Z) or :seven_segment (0 and 1).
- `gap:` (float) - default 1.0 - Pixels between lights.
- `label:` (string) - The board's name for screen readers; its text when blank.
- `light_size:` (float) - default 4.0 - Each light's diameter in pixels.
- `paused:` (boolean) - Holds the board still when true and runs it when false, whatever the pointer does; when not given, hovering the board stops it.
- `rows:` (integer) - default 5 - Rows of lights, at least 5; the letters grow by whole steps of 5 rows.
- `text:` (string) - default "" - The words that scroll across the board, drawn in capitals.
- `update_interval:` (float) - default 10.0 - Milliseconds between the extra steps the board takes on top of one column a frame: it scrolls 60 + 1000 / update_interval columns a second, the extra steps at most one a frame.
- PART `cult-ui-lightboard` - The box the board fills, as tall as its rows
- PART `cult-ui-lightboard-canvas` - The canvas the lights are drawn on, named for screen readers | states: data-drawing (drawing: is on (a pointer cursor))
- PART `cult-ui-lightboard-hint` - How to draw, for screen readers, when drawing: is on
- WIRING root: `community--cult-ui-lightboard` registers; values text, rows, light_size, gap, update_interval, font, draw_line_color, background_color, text_dim_color, text_bright_color, drawing, draw_state, paused (if)
- WIRING canvas: `community--cult-ui-lightboard` actions enter on mouseenter, leave on mouseleave, press on pointerdown, trace on pointermove, lift on pointerup/pointercancel/pointerleave; targets canvas
- RULE: text: scrolls across the board in capitals; the default font has A to Z and the space, font: :seven_segment the digits 0 and 1. Any other character draws as a space.
- RULE: rows: is at least 5; the font grows by whole steps (rows / 5) and the board is rows * (light_size + gap) pixels tall. Its columns fill the box's width.
- RULE: colors: takes draw_line, background, text_dim and text_bright, any CSS colour; the rest keep the original's. Put the board on a dark surface (class="dark bg-background" round it), as the original does.
- RULE: Buttons drive boards by id: data-cult-ui-lightboard-for: the ids, and data-cult-ui-lightboard-command: draw-state (cycles 0, 1, 2, 3, with data-cult-ui-lightboard-label: "... %{state}") or scroll (toggles the hold, with data-cult-ui-lightboard-label-held: and data-cult-ui-lightboard-label-running:).
