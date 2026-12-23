# community_magicui_floating3d_particles - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_floating3d_particles (`magicui_floating_3d_particles`)

Class: Community::MagicuiFloating3dParticles::Component - BEM block `community-magicui_floating3d_particles`.
- `color:` (string) - default "var(--chart-1)" - Any CSS color for the particles.
- `depth:` (float) - default 0.5 - Depth intensity from 0 (flat) to 1 (strong perspective).
- `drift:` (float) - default 0.8 - Vertical speed in pixels per frame at 60 fps; positive floats up, negative falls.
- `opacity:` (float) - default 0.3 - Mean particle opacity from 0 to 1, varied by 0.2 either way.
- `quantity:` (integer) - default 400 - Particles on a desktop viewport; a fifth of that under 768 px.
- `size:` (float) - default 5 - Mean particle radius in pixels, varied by 40 percent either way.
- PART `magicui-floating3d-particles` - The region the canvas fills
- PART `magicui-floating3d-particles-canvas` - The aria-hidden canvas the particles are drawn on
- WIRING root: `community--magicui-floating-3d-particles` registers; values quantity, size, opacity, drift, depth
- WIRING canvas: `community--magicui-floating-3d-particles` targets canvas
- RULE: Decoration: it fills the width and height of its parent, so give the parent a size, and position: relative if the content sits over it.
- RULE: color: is any CSS color (a theme variable works); depth: runs from 0 (flat) to 1 (strong perspective); a negative drift: falls.
