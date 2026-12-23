# community_svgl_mediawiki - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_svgl_mediawiki (`svgl_mediawiki`)

Class: Community::SvglMediawiki::Component - BEM block `community-svgl_mediawiki`.
- `decorative:` (boolean) - default false - Hidden from assistive technology, for a logo beside its own name.
- `label:` (string) - default "MediaWiki" - The accessible name.
- `size:` (integer) - default 40 - Height in px; the width follows the logo's proportions.
- `theme:` (symbol) - default "auto" - :auto draws the light-background drawing, and the dark-background one under the dark class; :light or :dark always draws that one.
- `wordmark:` (boolean) - default false - Draw the wordmark instead of the logo.
- PART `svgl-mediawiki` - The inline root: an image named by label:
- PART `svgl-mediawiki-logo` - The logo, one drawing for light and dark backgrounds
- PART `svgl-mediawiki-wordmark-light` - The wordmark drawn for a light background
- PART `svgl-mediawiki-wordmark-dark` - The wordmark drawn for a dark background
- RULE: size: is the height in px; the width follows the logo's proportions.
- RULE: It is an image named by label:; pass decorative: true when the logo sits beside its own name.
