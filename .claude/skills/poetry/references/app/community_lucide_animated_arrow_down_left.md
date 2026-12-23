# community_lucide_animated_arrow_down_left - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_arrow_down_left (`lucide_animated_arrow_down_left`)

Class: Community::LucideAnimatedArrowDownLeft::Component - BEM block `community-lucide_animated_arrow_down_left`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-arrow-down-left` - The inline root holding the svg
- PART `lucide-animated-arrow-down-left-head` - The corner stroke, which nudges up and right and back
- PART `lucide-animated-arrow-down-left-shaft` - The lower-left half of the shaft, which nudges up and right while shrinking toward its tip and back
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
