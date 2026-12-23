# community_motion_primitives_magnetic - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_magnetic (`motion_primitives_magnetic`)

Class: Community::MotionPrimitivesMagnetic::Component - BEM block `community-motion_primitives_magnetic`.
- `animate:` (boolean) - default true - Turns the pull off; the content renders the same at rest.
- `area:` (symbol) - one of self|parent|global, default "self" - What switches the pull on: self, parent or global.
- `intensity:` (float) - default 0.6 - How much of the pointer's distance the content follows.
- `range:` (integer) - default 100 - How close, in pixels, the pointer must be to the content's center.
- `spring:` (symbol) - one of gentle|snappy|bouncy, default "bouncy" - The spring the content follows: gentle, snappy or bouncy.
- PART `motion-primitives-magnetic` - The wrapper that moves with the pull | vars: --magnet-x (the pull along x, in pixels); --magnet-y (the pull along y, in pixels)
- WIRING root: `community--motion-primitives-magnetic` (if animate) registers; values intensity, range, area, spring
- RULE: Wrap one control or a small block; the pull is decoration and never the only cue that something is interactive.
- RULE: area: parent needs a parent element the pointer can enter, such as a card.
