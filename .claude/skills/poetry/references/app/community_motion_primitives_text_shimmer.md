# community_motion_primitives_text_shimmer - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_text_shimmer (`motion_primitives_text_shimmer`)

Class: Community::MotionPrimitivesTextShimmer::Component - BEM block `community-motion_primitives_text_shimmer`.
- `duration:` (float) - default 2 - Seconds for one sweep.
- `spread:` (float) - default 2 - Highlight half-width in pixels per character.
- `tag:` (string) - default "p" - The element that holds the text.
- `text:` (string) - required - The words to shimmer.
- PART `motion-primitives-text-shimmer` - The shimmering text
- RULE: Decoration for a short line of text such as a loading message; the text stays readable without the animation.
- RULE: tag: is the element that holds the text (p by default); spread: widens the highlight, duration: is seconds per sweep.
