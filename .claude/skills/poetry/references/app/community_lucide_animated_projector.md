# community_lucide_animated_projector - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_projector (`lucide_animated_projector`)

Class: Community::LucideAnimatedProjector::Component - BEM block `community-lucide_animated_projector`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-projector` - The inline root holding the svg
- PART `lucide-animated-projector-body` - The group holding the lens and the body
- PART `lucide-animated-projector-ray-1` - A ray that retracts and redraws
- PART `lucide-animated-projector-ray-2` - A ray that retracts and redraws
- PART `lucide-animated-projector-ray-3` - A ray that retracts and redraws
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
