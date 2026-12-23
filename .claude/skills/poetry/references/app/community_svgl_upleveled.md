# community_svgl_upleveled - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_svgl_upleveled (`svgl_upleveled`)

Class: Community::SvglUpleveled::Component - BEM block `community-svgl_upleveled`.
- `decorative:` (boolean) - default false - Hidden from assistive technology, for a logo beside its own name.
- `label:` (string) - default "UpLeveled" - The accessible name.
- `size:` (integer) - default 40 - Height in px; the width follows the logo's proportions.
- `wordmark:` (boolean) - default false - Draw the wordmark instead of the logo.
- PART `svgl-upleveled` - The inline root: an image named by label:
- PART `svgl-upleveled-logo` - The logo, one drawing for light and dark backgrounds
- PART `svgl-upleveled-wordmark` - The wordmark, one drawing for light and dark backgrounds
- RULE: size: is the height in px; the width follows the logo's proportions.
- RULE: It is an image named by label:; pass decorative: true when the logo sits beside its own name.
