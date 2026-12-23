# community_magicui_flickering_grid - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_flickering_grid (`magicui_flickering_grid`)

Class: Community::MagicuiFlickeringGrid::Component - BEM block `community-magicui_flickering_grid`.
- `color:` (string) - Any CSS color for the squares; the text color when left out.
- `flicker_chance:` (float) - default 0.3 - How likely a square is to change in a second, from 0 to 1 and beyond.
- `grid_gap:` (float) - default 6 - The gap between squares, in pixels.
- `height:` (integer) - A fixed height in pixels; the parent's height when left out.
- `max_opacity:` (float) - default 0.3 - The most opaque a square gets, from 0 to 1.
- `square_size:` (float) - default 4 - A square's side, in pixels.
- `width:` (integer) - A fixed width in pixels; the parent's width when left out.
- PART `magicui-flickering-grid` - The region the canvas fills
- PART `magicui-flickering-grid-canvas` - The aria-hidden canvas the squares are drawn on
- WIRING root: `community--magicui-flickering-grid` registers; values square_size, grid_gap, flicker_chance, max_opacity
- WIRING canvas: `community--magicui-flickering-grid` targets canvas
- RULE: Decoration: it fills the width and height of its parent, so give the parent a size, and position: relative if the content sits over it.
- RULE: The squares take the text color; set it with a text-* class or color:. Shape it with class: (a mask-image fade, inset, height).
