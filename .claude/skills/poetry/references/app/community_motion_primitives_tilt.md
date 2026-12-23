# community_motion_primitives_tilt - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_tilt (`motion_primitives_tilt`)

Class: Community::MotionPrimitivesTilt::Component - BEM block `community-motion_primitives_tilt`.
Content block REQUIRED (the surface that tilts, a card most often) - a blockless call raises.
- `animate:` (boolean) - default true - Turns the lean off; the content renders the same flat.
- `reverse:` (boolean) - default false - Leans the other way: toward the pointer instead of away.
- `rotation_factor:` (integer) - default 15 - The largest lean on each axis, in degrees (1 to 30).
- `spring:` (symbol) - one of gentle|snappy|bouncy, default "bouncy" - The spring the lean follows: gentle, snappy or bouncy.
- PART `motion-primitives-tilt` - The wrapper; data-reverse flips the lean of the tilt card inside | states: data-reverse (the lean is reversed)
- RULE: Never put a popover, menu, select, combobox, tooltip or hover card trigger inside a tilt: the tilted layer becomes the containing block for their fixed-position panels.
- RULE: The lean is decoration: nothing inside may depend on it, and the content reads the same flat.
