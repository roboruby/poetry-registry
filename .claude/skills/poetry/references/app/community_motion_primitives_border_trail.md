# community_motion_primitives_border_trail - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_border_trail (`motion_primitives_border_trail`)

Class: Community::MotionPrimitivesBorderTrail::Component - BEM block `community-motion_primitives_border_trail`.
- `color:` (string) - default "var(--muted-foreground)" - Trail color, any CSS color.
- `duration:` (float) - default 5 - Seconds per lap.
- `size:` (integer) - default 60 - Trail size in px.
- PART `motion-primitives-border-trail` - The masked ring overlay
- PART `motion-primitives-border-trail-dot` - The traveling block
- RULE: Place inside a relatively positioned container with rounded corners; the trail follows the container's radius.
- RULE: size: is the trail's width in px, duration: is seconds per lap, color: is any CSS color.
