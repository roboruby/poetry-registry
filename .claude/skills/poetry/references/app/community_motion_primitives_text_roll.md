# community_motion_primitives_text_roll - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_text_roll (`motion_primitives_text_roll`)

Class: Community::MotionPrimitivesTextRoll::Component - BEM block `community-motion_primitives_text_roll`.
- `duration:` (float) - default 0.5 - Seconds each letter takes to turn.
- `exit_delay:` (float) - default 0.2 - Extra seconds before the incoming letter starts turning.
- `stagger:` (float) - default 0.1 - Seconds between one letter and the next.
- `text:` (string) - default "Text roll" - The text to roll.
- PART `motion-primitives-text-roll` - The inline root
- PART `motion-primitives-text-roll-letter` - One letter's 3D stage
- RULE: Decorative headline text: the full text is also given to screen readers once, the letters are hidden from them.
- RULE: It rolls once on load; for a roll on hover or repeat, change the markup rather than this component.
