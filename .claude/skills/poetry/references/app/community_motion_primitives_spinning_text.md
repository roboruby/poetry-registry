# community_motion_primitives_spinning_text - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_spinning_text (`motion_primitives_spinning_text`)

Class: Community::MotionPrimitivesSpinningText::Component - BEM block `community-motion_primitives_spinning_text`.
- `duration:` (float) - default 10 - Seconds per full turn.
- `font_size:` (float) - default 1 - Letter size in rem.
- `radius:` (float) - default 5 - Circle radius in ch.
- `reverse:` (boolean) - default false - Turn counter-clockwise.
- `text:` (string) - default "" - The text to set around the circle.
- PART `motion-primitives-spinning-text` - The turning ring
- PART `motion-primitives-spinning-text-letter` - One letter on the circle
- RULE: text: is the whole string; it is split into letters placed on a circle. End it with a separator so the ring closes.
- RULE: Give the element a size with a class; the ring is centered in it. radius: is in ch and font_size: in rem.
