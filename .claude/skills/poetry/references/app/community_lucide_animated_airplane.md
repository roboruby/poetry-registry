# community_lucide_animated_airplane - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_airplane (`lucide_animated_airplane`)

Class: Community::LucideAnimatedAirplane::Component - BEM block `community-lucide_animated_airplane`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-airplane` - The inline root holding the svg
- PART `lucide-animated-airplane-plane` - The plane body, which shrinks and flies off
- PART `lucide-animated-airplane-line-1` - The first speed line
- PART `lucide-animated-airplane-line-2` - The second speed line
- PART `lucide-animated-airplane-line-3` - The third speed line
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
