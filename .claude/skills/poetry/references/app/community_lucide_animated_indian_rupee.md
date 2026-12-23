# community_lucide_animated_indian_rupee - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_indian_rupee (`lucide_animated_indian_rupee`)

Class: Community::LucideAnimatedIndianRupee::Component - BEM block `community-lucide_animated_indian_rupee`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-indian-rupee` - The inline root holding the svg
- PART `lucide-animated-indian-rupee-curve` - The curve stroke, which draws in
- PART `lucide-animated-indian-rupee-base` - The base stroke, which draws in
- PART `lucide-animated-indian-rupee-leg` - The leg stroke, which draws in
- PART `lucide-animated-indian-rupee-top-bar` - The top bar stroke, which draws in
- PART `lucide-animated-indian-rupee-middle-bar` - The middle bar stroke, which draws in
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
