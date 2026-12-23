# community_magicui_particles - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_particles (`magicui_particles`)

Class: Community::MagicuiParticles::Component - BEM block `community-magicui_particles`.
- `color:` (string) - Any CSS color for the dots; the text color when left out.
- `ease:` (float) - default 50 - How slowly the dots catch up with the mouse; higher is slower.
- `quantity:` (integer) - default 100 - How many dots, drawn twice over as the original draws them (100 shows 200).
- `size:` (float) - default 0.4 - The smallest dot radius in pixels; each dot adds 0 or 1 to it.
- `staticity:` (float) - default 50 - How little the dots follow the mouse; lower pulls them harder.
- `vx:` (float) - default 0 - A steady horizontal drift, in pixels per frame at 60 fps.
- `vy:` (float) - default 0 - A steady vertical drift, in pixels per frame at 60 fps.
- PART `magicui-particles` - The region the canvas fills
- PART `magicui-particles-canvas` - The aria-hidden canvas the dots are drawn on
- WIRING root: `community--magicui-particles` registers; values quantity, staticity, ease, size, vx, vy
- WIRING canvas: `community--magicui-particles` targets canvas
- RULE: Decoration: it fills the width and height of its parent, so give the parent a size, and position: relative if the content sits over it.
- RULE: The dots take the text color; set it with a text-* class or color:. A lower staticity: pulls harder toward the mouse; a higher ease: follows it more slowly.
