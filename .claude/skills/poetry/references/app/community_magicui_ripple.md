# community_magicui_ripple - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_ripple (`magicui_ripple`)

Class: Community::MagicuiRipple::Component - BEM block `community-magicui_ripple`.
- `count:` (integer) - default 8 - Number of rings.
- `duration:` (string) - default "2s" - Pulse length as a CSS time.
- `opacity:` (float) - default 0.24 - Opacity of the innermost ring; each ring is 0.03 fainter.
- `size:` (integer) - default 210 - Diameter in px of the innermost ring.
- PART `magicui-ripple` - The masked layer filling its container
- PART `magicui-ripple-ring` - One ring
- RULE: Decoration only: place it in a relative container; it is aria-hidden and ignores pointer events.
