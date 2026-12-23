# community_svgl_http_dynamic_streaming - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_svgl_http_dynamic_streaming (`svgl_http_dynamic_streaming`)

Class: Community::SvglHttpDynamicStreaming::Component - BEM block `community-svgl_http_dynamic_streaming`.
- `decorative:` (boolean) - default false - Hidden from assistive technology, for a logo beside its own name.
- `label:` (string) - default "HTTP Dynamic Streaming" - The accessible name.
- `size:` (integer) - default 40 - Height in px; the width follows the logo's proportions.
- PART `svgl-http-dynamic-streaming` - The inline root: an image named by label:
- PART `svgl-http-dynamic-streaming-logo` - The logo, one drawing for light and dark backgrounds
- RULE: size: is the height in px; the width follows the logo's proportions.
- RULE: It is an image named by label:; pass decorative: true when the logo sits beside its own name.
