# community_motion_primitives_scroll_progress - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_scroll_progress (`motion_primitives_scroll_progress`)

Class: Community::MotionPrimitivesScrollProgress::Component - BEM block `community-motion_primitives_scroll_progress`.
- `color:` (string) - default "var(--foreground)" - The bar's colour, any CSS colour.
- `container:` (string) - The id of the element that scrolls, the original's containerRef; the page when blank.
- `position:` (symbol) - one of top|bottom|inline, default "top" - top or bottom pins the bar to the viewport edge; inline leaves it in place.
- `spring:` (any) - default {"stiffness" => 200, "damping" => 50} - The spring the bar trails the scroll on: { stiffness:, damping:, mass: } or a poetry-motion spring token; nil follows the scroll exactly.
- `target:` (string) - The id of the element whose scroll the bar follows; the page when blank.
- PART `motion-primitives-scroll-progress` - The bar
- RULE: Use one per page, for long reading; it is decorative. color: takes any CSS colour.
