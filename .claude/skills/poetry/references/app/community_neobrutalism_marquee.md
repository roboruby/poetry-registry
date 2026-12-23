# community_neobrutalism_marquee - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_neobrutalism_marquee (`neobrutalism_marquee`)

Class: Community::NeobrutalismMarquee::Component - BEM block `community-neobrutalism_marquee`.
- `duration:` (integer) - default 5 - Seconds for one full loop.
- `items:` (any) - required - The strings that scroll, in order.
- `label:` (string) - default "Marquee" - The region's accessible name.
- `repeat:` (integer) - default 4 - How many copies make the loop (2 to 6).
- PART `neobrutalism-marquee` - The marquee, a poetry_marquee inside a box (its marquee parts are inside)
- PART `neobrutalism-marquee-item` - One string of the loop
- RULE: items: is an array of strings. The marquee repeats them for the loop, so the copies after the first are aria-hidden and inert.
- RULE: Give label: when the band means something; keep the pause control, a loop this long needs one.
