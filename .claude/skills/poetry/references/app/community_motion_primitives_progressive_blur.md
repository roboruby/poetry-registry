# community_motion_primitives_progressive_blur - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_progressive_blur (`motion_primitives_progressive_blur`)

Class: Community::MotionPrimitivesProgressiveBlur::Component - BEM block `community-motion_primitives_progressive_blur`.
- `blur_intensity:` (float) - default 0.25 - Pixels of blur added per band.
- `blur_layers:` (integer) - default 8 - Number of blur bands.
- `direction:` (string) - default "bottom" - Edge of strongest blur: top, right, bottom or left.
- PART `motion-primitives-progressive-blur` - The pointer-transparent wrapper
- PART `motion-primitives-progressive-blur-layer` - One masked backdrop-blur band
- RULE: Position it over the content with class:, inside a relatively positioned container.
- RULE: The edge named by direction: is where the blur is strongest.
