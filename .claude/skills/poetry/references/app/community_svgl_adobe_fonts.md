# community_svgl_adobe_fonts - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_svgl_adobe_fonts (`svgl_adobe_fonts`)

Class: Community::SvglAdobeFonts::Component - BEM block `community-svgl_adobe_fonts`.
- `decorative:` (boolean) - default false - Hidden from assistive technology, for a logo beside its own name.
- `label:` (string) - default "Adobe Fonts" - The accessible name.
- `size:` (integer) - default 40 - Height in px; the width follows the logo's proportions.
- PART `svgl-adobe-fonts` - The inline root: an image named by label:
- PART `svgl-adobe-fonts-logo` - The logo, one drawing for light and dark backgrounds
- RULE: size: is the height in px; the width follows the logo's proportions.
- RULE: It is an image named by label:; pass decorative: true when the logo sits beside its own name.
