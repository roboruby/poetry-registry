# community_svgl_mercado_libre - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_svgl_mercado_libre (`svgl_mercado_libre`)

Class: Community::SvglMercadoLibre::Component - BEM block `community-svgl_mercado_libre`.
- `decorative:` (boolean) - default false - Hidden from assistive technology, for a logo beside its own name.
- `label:` (string) - default "Mercado Libre" - The accessible name.
- `size:` (integer) - default 40 - Height in px; the width follows the logo's proportions.
- `wordmark:` (boolean) - default false - Draw the wordmark instead of the logo.
- PART `svgl-mercado-libre` - The inline root: an image named by label:
- PART `svgl-mercado-libre-logo` - The logo, one drawing for light and dark backgrounds
- PART `svgl-mercado-libre-wordmark` - The wordmark, one drawing for light and dark backgrounds
- RULE: size: is the height in px; the width follows the logo's proportions.
- RULE: It is an image named by label:; pass decorative: true when the logo sits beside its own name.
