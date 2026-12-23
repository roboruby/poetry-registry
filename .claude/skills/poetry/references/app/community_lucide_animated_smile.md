# community_lucide_animated_smile - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_smile (`lucide_animated_smile`)

Class: Community::LucideAnimatedSmile::Component - BEM block `community-lucide_animated_smile`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-smile` - The inline root holding the svg
- PART `lucide-animated-smile-face` - The svg itself, which scales, rocks and thickens its stroke
- PART `lucide-animated-smile-mouth` - The mouth, which widens
- PART `lucide-animated-smile-eye-left` - The left eye
- PART `lucide-animated-smile-eye-right` - The right eye
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
