# community_motion_primitives_text_scramble - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_text_scramble (`motion_primitives_text_scramble`)

Class: Community::MotionPrimitivesTextScramble::Component - BEM block `community-motion_primitives_text_scramble`.
- `as:` (symbol) - one of p|span|div|h1|h2|h3|h4|h5|h6, default "p" - The tag: p, span, div or h1 to h6.
- `characters:` (string) - default "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789" - The characters the scramble draws from.
- `duration:` (float) - default 0.8 - Seconds the whole scramble takes.
- `speed:` (float) - default 0.04 - Seconds between frames.
- `text:` (string) - required - The finished text.
- `trigger:` (boolean) - default true - Scramble when the page loads.
- PART `motion-primitives-text-scramble` - The text element
- WIRING root: `community--motion-primitives-text-scramble` registers; values duration, speed, characters, trigger
- RULE: text: is the finished text; duration: is seconds for the whole run and speed: seconds between frames.
- RULE: trigger: false renders the text still; the scramble action on the controller runs it on demand.
