# community_lucide_animated_a_arrow_down - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_a_arrow_down (`lucide_animated_a_arrow_down`)

Class: Community::LucideAnimatedAArrowDown::Component - BEM block `community-lucide_animated_a_arrow_down`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-a-arrow-down` - The inline root holding the svg
- PART `lucide-animated-a-arrow-down-letter` - The letter A's two strokes, which scale and fade in
- PART `lucide-animated-a-arrow-down-arrow` - The arrow's two strokes, which drop and fade in
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
