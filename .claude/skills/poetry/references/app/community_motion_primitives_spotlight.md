# community_motion_primitives_spotlight - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_spotlight (`motion_primitives_spotlight`)

Class: Community::MotionPrimitivesSpotlight::Component - BEM block `community-motion_primitives_spotlight`.
- `animate:` (boolean) - default true - Turns the light off; the parent reads the same without it.
- `colors:` (any) - Three CSS colours for the gradient's centre, middle and edge; the theme's foreground by default.
- `size:` (integer) - default 200 - The circle's diameter in pixels.
- `spring:` (symbol) - one of gentle|snappy|bouncy, default "gentle" - The spring the light follows: gentle (no bounce), snappy or bouncy.
- PART `motion-primitives-spotlight` - The blurred circle of light | states: data-active (a pointer is over the parent; the light shows) | vars: --spotlight-x (the pointer's x within the parent, sprung); --spotlight-y (the pointer's y within the parent, sprung); --spotlight-size (the circle's diameter (size:)); --spotlight-from (the gradient's centre colour); --spotlight-via (the gradient's middle colour); --spotlight-to (the gradient's edge colour)
- WIRING root: `community--motion-primitives-spotlight` (if animate) registers; values spring
- RULE: Render it inside the element it lights; that element takes relative overflow-hidden and its content relative.
- RULE: colors: takes three CSS colours (centre, middle, edge); the light is decoration and never carries state.
