# community_lucide_animated_hat_glasses - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_hat_glasses (`lucide_animated_hat_glasses`)

Class: Community::LucideAnimatedHatGlasses::Component - BEM block `community-lucide_animated_hat_glasses`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-hat-glasses` - The inline root holding the svg
- PART `lucide-animated-hat-glasses-hat` - The hat's brim path and the line under it, which tip and lift
- PART `lucide-animated-hat-glasses-glasses` - The bridge and the two lenses, which dip after the hat
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
