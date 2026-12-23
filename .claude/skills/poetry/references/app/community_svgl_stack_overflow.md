# community_svgl_stack_overflow - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_svgl_stack_overflow (`svgl_stack_overflow`)

Class: Community::SvglStackOverflow::Component - BEM block `community-svgl_stack_overflow`.
- `decorative:` (boolean) - default false - Hidden from assistive technology, for a logo beside its own name.
- `label:` (string) - default "Stack Overflow" - The accessible name.
- `size:` (integer) - default 40 - Height in px; the width follows the logo's proportions.
- `wordmark:` (boolean) - default false - Draw the wordmark instead of the logo.
- PART `svgl-stack-overflow` - The inline root: an image named by label:
- PART `svgl-stack-overflow-logo` - The logo, one drawing for light and dark backgrounds
- PART `svgl-stack-overflow-wordmark` - The wordmark, one drawing for light and dark backgrounds
- RULE: size: is the height in px; the width follows the logo's proportions.
- RULE: It is an image named by label:; pass decorative: true when the logo sits beside its own name.
