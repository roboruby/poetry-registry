# community_svgl_chromium - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_svgl_chromium (`svgl_chromium`)

Class: Community::SvglChromium::Component - BEM block `community-svgl_chromium`.
- `decorative:` (boolean) - default false - Hidden from assistive technology, for a logo beside its own name.
- `label:` (string) - default "Chromium" - The accessible name.
- `size:` (integer) - default 40 - Height in px; the width follows the logo's proportions.
- PART `svgl-chromium` - The inline root: an image named by label:
- PART `svgl-chromium-logo` - The logo, one drawing for light and dark backgrounds
- RULE: size: is the height in px; the width follows the logo's proportions.
- RULE: It is an image named by label:; pass decorative: true when the logo sits beside its own name.
