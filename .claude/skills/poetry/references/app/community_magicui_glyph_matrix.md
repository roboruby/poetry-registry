# community_magicui_glyph_matrix - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_glyph_matrix (`magicui_glyph_matrix`)

Class: Community::MagicuiGlyphMatrix::Component - BEM block `community-magicui_glyph_matrix`.
- `cell_size:` (float) - default 14 - A cell's side in pixels; the font is two pixels smaller.
- `color:` (string) - Any CSS color for the glyphs; the muted text color when left out.
- `fade_bottom:` (float) - default 0.6 - How far the glyphs fade toward the bottom, from 0 (not at all) to 1.
- `glyphs:` (string) - default "01·•+*/\\<>=", required - The characters each cell picks from.
- `interval:` (float) - default 90 - Milliseconds between ticks.
- `mutation_rate:` (float) - default 0.04 - The share of cells, from 0 to 1, that change each tick.
- PART `magicui-glyph-matrix` - The region the canvas fills
- PART `magicui-glyph-matrix-canvas` - The aria-hidden canvas the glyphs are drawn on
- WIRING root: `community--magicui-glyph-matrix` registers; values glyphs, cell_size, mutation_rate, interval, fade_bottom
- WIRING canvas: `community--magicui-glyph-matrix` targets canvas
- RULE: Decoration: it fills the width and height of its parent, so give the parent a size, and position: relative if the content sits over it.
- RULE: The glyphs take the text color; set it with a text-* class or color:. Shape it with class: (a mask-image fade, inset, height).
