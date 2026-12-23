# community_lucide_animated_align_center - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_align_center (`lucide_animated_align_center`)

Class: Community::LucideAnimatedAlignCenter::Component - BEM block `community-lucide_animated_align_center`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-align-center` - The inline root holding the svg
- PART `lucide-animated-align-center-line` - The middle line, which shakes sideways
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
