# community_svgl_soundcloud - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_svgl_soundcloud (`svgl_soundcloud`)

Class: Community::SvglSoundcloud::Component - BEM block `community-svgl_soundcloud`.
- `decorative:` (boolean) - default false - Hidden from assistive technology, for a logo beside its own name.
- `label:` (string) - default "SoundCloud" - The accessible name.
- `size:` (integer) - default 40 - Height in px; the width follows the logo's proportions.
- `theme:` (symbol) - default "auto" - :auto draws the light-background drawing, and the dark-background one under the dark class; :light or :dark always draws that one.
- `wordmark:` (boolean) - default false - Draw the wordmark instead of the logo.
- PART `svgl-soundcloud` - The inline root: an image named by label:
- PART `svgl-soundcloud-logo-light` - The logo drawn for a light background
- PART `svgl-soundcloud-logo-dark` - The logo drawn for a dark background
- PART `svgl-soundcloud-wordmark-light` - The wordmark drawn for a light background
- PART `svgl-soundcloud-wordmark-dark` - The wordmark drawn for a dark background
- RULE: size: is the height in px; the width follows the logo's proportions.
- RULE: It is an image named by label:; pass decorative: true when the logo sits beside its own name.
