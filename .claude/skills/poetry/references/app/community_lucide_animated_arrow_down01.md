# community_lucide_animated_arrow_down01 - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_arrow_down01 (`lucide_animated_arrow_down_0_1`)

Class: Community::LucideAnimatedArrowDown01::Component - BEM block `community-lucide_animated_arrow_down01`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-arrow-down01` - The inline root holding the svg
- PART `lucide-animated-arrow-down01-zero` - The 0 (a rounded rect), which drops 10 units
- PART `lucide-animated-arrow-down01-one` - The 1 (two strokes), which rises 10 units
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
