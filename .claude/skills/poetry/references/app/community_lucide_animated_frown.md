# community_lucide_animated_frown - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_frown (`lucide_animated_frown`)

Class: Community::LucideAnimatedFrown::Component - BEM block `community-lucide_animated_frown`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-frown` - The inline root holding the svg
- PART `lucide-animated-frown-face` - The svg itself, which swells and tilts as a whole
- PART `lucide-animated-frown-mouth` - The mouth, which sinks and redraws
- PART `lucide-animated-frown-eye-left` - The left eye dot, which bounces
- PART `lucide-animated-frown-eye-right` - The right eye dot, which bounces
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
