# community_magicui_meteors - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_meteors (`magicui_meteors`)

Class: Community::MagicuiMeteors::Component - BEM block `community-magicui_meteors`.
- `angle:` (integer) - default 215 - Fall angle in degrees.
- `max_delay:` (float) - default 1.2 - Longest start delay, seconds.
- `max_duration:` (integer) - default 10 - Longest fall, seconds.
- `min_delay:` (float) - default 0.2 - Shortest start delay, seconds.
- `min_duration:` (integer) - default 2 - Shortest fall, seconds.
- `number:` (integer) - default 20 - How many meteors.
- `seed:` (integer) - default 1 - Seed for the placement, so renders are stable.
- PART `magicui-meteors` - The overlay that holds the streaks
- PART `magicui-meteors-meteor` - One meteor head
- PART `magicui-meteors-tail` - The fading tail of a meteor
- RULE: Decoration only: place it inside a relatively positioned box; it fills that box and ignores pointer events.
- RULE: Colors follow the theme; pass class: to change the streak color.
