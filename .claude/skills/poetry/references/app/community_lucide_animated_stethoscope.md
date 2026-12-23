# community_lucide_animated_stethoscope - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_stethoscope (`lucide_animated_stethoscope`)

Class: Community::LucideAnimatedStethoscope::Component - BEM block `community-lucide_animated_stethoscope`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-stethoscope` - The inline root holding the svg
- PART `lucide-animated-stethoscope-earpiece-right` - The right earpiece, which draws on last
- PART `lucide-animated-stethoscope-earpiece-left` - The left earpiece, which draws on last
- PART `lucide-animated-stethoscope-tube` - The tube, which draws on last
- PART `lucide-animated-stethoscope-hose` - The hose, which draws on second
- PART `lucide-animated-stethoscope-chest` - The chest piece, which draws on first
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
