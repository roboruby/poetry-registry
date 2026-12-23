# community_astryx_component_visually_hidden - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_visually_hidden (`astryx_component_visually_hidden`)

Class: Community::AstryxComponentVisuallyHidden::Component - BEM block `community-astryx_component_visually_hidden`.
Content block REQUIRED (the text to expose to assistive technology) - a blockless call raises.
- `as:` (symbol) - default "span" - The element it renders as: span (inline) by default; div, h2, ... for block content.
- PART `astryx-component-visually-hidden` - The one element, clipped to a 1px box at the top inline-start corner
- RULE: Use it for text a screen reader needs and a sighted person does not: an icon-only control's name, a heading to navigate by, context for a figure.
- RULE: It takes no class: or style: (they are dropped, so nothing can show it). Pass as: :div for block content, and id: so an aria-describedby can name it.
- RULE: It is not a live region: to announce a change, put role="status" on a visible region.
