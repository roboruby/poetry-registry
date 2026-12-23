# community_motion_primitives_text_shimmer_wave - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_text_shimmer_wave (`motion_primitives_text_shimmer_wave`)

Class: Community::MotionPrimitivesTextShimmerWave::Component - BEM block `community-motion_primitives_text_shimmer_wave`.
- `as:` (symbol) - default "p" - The element: div, h1 to h6, p or span.
- `duration:` (float) - default 1.0 - Seconds each letter takes to wave.
- `rotate_y_distance:` (float) - default 10 - Peak turn of a letter around its vertical axis, in degrees.
- `scale_distance:` (float) - default 1.1 - Peak scale of a letter.
- `spread:` (float) - default 1.0 - How many letters wave at once; higher is a tighter wave.
- `text:` (string) - required - The text to animate.
- `x_distance:` (float) - default 2 - How far a letter moves right, in px.
- `y_distance:` (float) - default -2 - How far a letter moves down (negative is up), in px.
- `z_distance:` (float) - default 10 - How far a letter lifts toward the viewer, in px.
- PART `motion-primitives-text-shimmer-wave` - The text element
- PART `motion-primitives-text-shimmer-wave-char` - One letter, the element that waves
- RULE: text: is the real text, read whole by screen readers; the letters are decoration.
- RULE: Keep it to a short line; spread: above 1 makes several letters move at once.
