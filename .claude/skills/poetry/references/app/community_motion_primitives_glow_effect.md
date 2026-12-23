# community_motion_primitives_glow_effect - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_glow_effect (`motion_primitives_glow_effect`)

Class: Community::MotionPrimitivesGlowEffect::Component - BEM block `community-motion_primitives_glow_effect`.
- `blur:` (symbol) - one of softest|soft|medium|strong|stronger|strongest|none, default "medium", required - The blur preset: softest, soft, medium, strong, stronger, strongest or none.
- `mode:` (symbol) - one of rotate|pulse|breathe|color_shift|flow_horizontal|static, default "rotate", required - rotate (a turning conic gradient), pulse, breathe, color_shift, flow_horizontal or static.
- `blur_px:` (integer) - An exact blur radius in px, in place of the blur: preset.
- `colors:` (any) - default ["var(--chart-1)", "var(--chart-2)", "var(--chart-3)", "var(--chart-4)"] - CSS colors of the glow, in order. The stepping modes use the first six.
- `duration:` (float) - default 5.0 - Seconds per turn or per pass through the colors.
- `scale:` (float) - default 1.0 - Scale of the glow layer relative to its container.
- PART `motion-primitives-glow-effect` - The blurred gradient layer
- RULE: Render it first inside a relatively positioned wrapper; the content above it takes `relative` so it paints over the glow.
- RULE: colors: takes any CSS colors; mode: picks the motion, blur: the softness (or blur_px: for an exact radius).
