# community_lucide_animated_x - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_x (`lucide_animated_x`)

Class: Community::LucideAnimatedX::Component - BEM block `community-lucide_animated_x`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-x` - The inline root holding the svg
- PART `lucide-animated-x-stroke-1` - The first stroke, which draws in at once
- PART `lucide-animated-x-stroke-2` - The second stroke, which draws in 0.2s later
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
