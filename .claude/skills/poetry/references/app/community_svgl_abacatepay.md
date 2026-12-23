# community_svgl_abacatepay - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_svgl_abacatepay (`svgl_abacatepay`)

Class: Community::SvglAbacatepay::Component - BEM block `community-svgl_abacatepay`.
- `decorative:` (boolean) - default false - Hidden from assistive technology, for a logo beside its own name.
- `label:` (string) - default "AbacatePay" - The accessible name.
- `size:` (integer) - default 40 - Height in px; the width follows the logo's proportions.
- `wordmark:` (boolean) - default false - Draw the wordmark instead of the logo.
- PART `svgl-abacatepay` - The inline root: an image named by label:
- PART `svgl-abacatepay-logo` - The logo, one drawing for light and dark backgrounds
- PART `svgl-abacatepay-wordmark` - The wordmark, one drawing for light and dark backgrounds
- RULE: size: is the height in px; the width follows the logo's proportions.
- RULE: It is an image named by label:; pass decorative: true when the logo sits beside its own name.
