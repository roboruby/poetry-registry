# community_astryx_component_timer - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_timer (`astryx_component_timer`)

Class: Community::AstryxComponentTimer::Component - BEM block `community-astryx_component_timer`.
- `color:` (symbol) - one of primary|secondary|disabled|placeholder|accent|inherit, default "secondary" - The colour role: primary, secondary, disabled, placeholder, accent or inherit.
- `live:` (boolean) - default true - Keeps the text moving from the browser's clock.
- `now:` (any) - The instant the server's text is reckoned against (a Time or epoch milliseconds); the time of the render when blank.
- `size:` (symbol) - one of 4xs|3xs|2xs|xsm|sm|base|lg|xl|2xl|3xl|4xl - A size of the Text scale over the type's.
- `start_time:` (any) - When the work began: a Time or epoch milliseconds. Blank counts from the moment the page connects.
- `time_format:` (symbol) - one of elapsed|clock, default "elapsed" - elapsed ("2m 08s") or clock ("2:08").
- `type:` (symbol) - one of body|large|label|supporting|code|display_1|display_2|display_3|inherit, default "supporting" - The Text type: body, large, label, supporting, code, display_1-3 or inherit.
- `weight:` (symbol) - one of normal|medium|semibold|bold - A weight over the type's: normal, medium, semibold, bold.
- PART `astryx-component-timer` - The <time> element, which carries the Text item's class and data attributes | states: data-type=body|large|label|supporting|code|display-1|display-2|display-3|inherit (always - the Text type); data-color=primary|secondary|disabled|placeholder|accent|inherit (always - the colour role); data-format=elapsed|clock (always - the format)
- WIRING live: `community--astryx-component-timer` registers; values start, format
- RULE: time_format: (never format:) is :elapsed (the default) or :clock.
- RULE: Pass now: in a demo or a test so the server's text is the same on every render; live: false stops the browser's clock.
- RULE: Inside running text pass type: :inherit and color: :inherit.
