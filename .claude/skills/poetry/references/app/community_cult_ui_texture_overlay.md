# community_cult_ui_texture_overlay - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_texture_overlay (`cult_ui_texture_overlay`)

Class: Community::CultUiTextureOverlay::Component - BEM block `community-cult_ui_texture_overlay`.
- `opacity:` (float) - default nil - The layer's opacity from 0 to 1; 1 when left out.
- `texture:` (symbol) - one of dots|grid|noise|crosshatch|diagonal|scattered_dots|halftone|triangular|chevron|paper_grain|horizontal_lines|vertical_lines|none, required - The pattern: dots, grid, noise, crosshatch, diagonal, scattered_dots, halftone, triangular, chevron, paper_grain, horizontal_lines, vertical_lines or none.
- PART `cult-ui-texture-overlay` - The decorative layer filling its positioned parent; nothing is drawn for none | states: data-texture=dots|grid|noise|crosshatch|diagonal|scattered_dots|halftone|triangular|chevron|paper_grain|horizontal_lines|vertical_lines|none (always - the pattern drawn)
- RULE: The texture is decoration: it is hidden from assistive technology and never carries meaning.
- RULE: Put the overlay inside a positioned, overflow-hidden box and lift the content above it with relative.
- RULE: opacity: is always written on the layer itself, so a class cannot change it: pass opacity: instead.
